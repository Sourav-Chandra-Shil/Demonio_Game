extends Node
## HTTPS client with device-bound, passwordless guest profiles.
## Refresh tokens are private local credentials; never expose them in logs or UI.

const PROJECT_URL := "https://iddljknwawdhlvswlcij.supabase.co"
const PUBLIC_KEY := "sb_publishable_KCqM0fUv5AoarAvm8FB8Zg_c_UgyL1Y"
const QUEUE_PATH := "user://demonio_cloud_pending_v1.cfg"
const SESSION_PATH := "user://demonio_guest_sessions_v1.cfg"
var _session_key: String = ""

var user_id: String = ""
var _access_token: String = ""
var _refresh_token: String = ""
var _expires_at: float = 0.0
var _refreshing: bool = false
var _session_generation: int = 0
var _pending: Dictionary = {}
var syncing: bool = false
var last_sync_error: String = ""

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(QUEUE_PATH) == OK:
		var saved: Variant = cfg.get_value("cloud", "pending", {})
		if saved is Dictionary:
			_pending = saved

func _request(path: String, payload: Dictionary, token: String = "") -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 15.0
	add_child(req)
	var headers := PackedStringArray(["apikey: " + PUBLIC_KEY, "Content-Type: application/json", "Accept: application/json"])
	if not token.is_empty():
		headers.append("Authorization: Bearer " + token)
	var err: int = req.request(PROJECT_URL + path, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		req.queue_free()
		return {"ok": false, "status": 0, "error": "Could not start network request."}
	var response: Array = await req.request_completed
	req.queue_free()
	var status: int = int(response[1])
	if int(response[0]) != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": status, "error": "Network unavailable or request timed out."}
	var body: PackedByteArray = response[3]
	var data: Variant = JSON.parse_string(body.get_string_from_utf8())
	if status >= 200 and status < 300:
		return {"ok": true, "status": status, "data": data}
	var message: String = "Server returned HTTP %d." % status
	if data is Dictionary:
		message = str(data.get("msg", data.get("message", data.get("error_description", message))))
	return {"ok": false, "status": status, "error": message.left(180)}

func _store_session(data: Dictionary) -> bool:
	var user: Variant = data.get("user", {})
	if not (user is Dictionary):
		return false
	var uid: String = str(user.get("id", ""))
	var token: String = str(data.get("access_token", ""))
	var refresh: String = str(data.get("refresh_token", ""))
	if uid.is_empty() or token.is_empty() or refresh.is_empty():
		return false
	if not user_id.is_empty() and user_id != uid:
		return false
	user_id = uid
	_access_token = token
	_refresh_token = refresh
	_expires_at = Time.get_unix_time_from_system() + float(data.get("expires_in", 3600))
	return true

# Email is unverified registration metadata, NOT an authentication credential.
# A returning player proves possession of the saved refresh token on this device.
func authenticate_email(email: String) -> Dictionary:
	clear_session()
	_session_key = email.strip_edges().to_lower().sha256_text()
	var cfg := ConfigFile.new()
	var load_error: Error = cfg.load(SESSION_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return {"ok": false, "error": "Local profile storage could not be read."}
	var saved: Variant = cfg.get_value(_session_key, "refresh_token", "")
	var saved_uid: String = str(cfg.get_value(_session_key, "user_id", ""))
	var result: Dictionary
	if saved is String and not saved.is_empty():
		user_id = saved_uid
		result = await _request("/auth/v1/token?grant_type=refresh_token", {"refresh_token": saved})
	else:
		# Anonymous sign-in gives a real authenticated UUID without sending email.
		# The address is kept only as private user metadata, not auth.users.email.
		result = await _request("/auth/v1/signup", {"data": {"registration_email": email.strip_edges().to_lower()}})
	if not result.get("ok", false):
		var message: String = str(result.get("error", "Could not connect."))
		clear_session()
		return {"ok": false, "error": message}
	var data: Variant = result.get("data")
	if not (data is Dictionary) or not _store_session(data):
		clear_session()
		return {"ok": false, "error": "No valid guest session returned."}
	if not _save_guest_session():
		clear_session()
		return {"ok": false, "error": "Could not save the device login. Check local storage permissions."}
	return {"ok": true}

func _save_guest_session() -> bool:
	if _session_key.is_empty() or user_id.is_empty() or _refresh_token.is_empty():
		return false
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(SESSION_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return false
	cfg.set_value(_session_key, "user_id", user_id)
	cfg.set_value(_session_key, "refresh_token", _refresh_token)
	return cfg.save(SESSION_PATH) == OK


func clear_session() -> void:
	_session_generation += 1
	_session_key = ""
	user_id = ""
	_access_token = ""
	_refresh_token = ""
	_expires_at = 0.0
	last_sync_error = ""

func _ensure_session(force: bool = false) -> bool:
	if user_id.is_empty():
		return false
	var generation: int = _session_generation
	if _refreshing:
		while _refreshing:
			await get_tree().process_frame
		return generation == _session_generation and not _access_token.is_empty() and _expires_at > Time.get_unix_time_from_system()
	if not force and _expires_at > Time.get_unix_time_from_system() + 60.0:
		return true
	_refreshing = true
	var result: Dictionary = await _request("/auth/v1/token?grant_type=refresh_token", {"refresh_token": _refresh_token})
	var ok: bool = false
	if generation == _session_generation and result.get("ok", false) and result.get("data") is Dictionary:
		ok = _store_session(result["data"])
		if ok and not _save_guest_session():
			push_warning("Demonio could not persist the refreshed device session.")
	_refreshing = false
	return ok

func call_rpc(function_name: String, params: Dictionary = {}) -> Dictionary:
	var generation: int = _session_generation
	var valid: bool = await _ensure_session()
	if not valid or generation != _session_generation:
		return {"ok": false, "error": "Session unavailable. Check connection or log in again."}
	var path: String = "/rest/v1/rpc/" + function_name
	var used_token: String = _access_token
	var result: Dictionary = await _request(path, params, used_token)
	if generation != _session_generation:
		return {"ok": false, "error": "Profile changed."}
	if int(result.get("status", 0)) == 401:
		var refreshed: bool = _access_token != used_token and not _access_token.is_empty()
		if not refreshed:
			refreshed = await _ensure_session(true)
		if refreshed and generation == _session_generation:
			result = await _request(path, params, _access_token)
	if generation != _session_generation:
		return {"ok": false, "error": "Profile changed."}
	return result

func pending_runs() -> Array:
	var runs: Variant = _pending.get(user_id, [])
	if runs is Array:
		return runs.duplicate(true)
	return []

func pending_count() -> int:
	return pending_runs().size()

func _save_queue() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("cloud", "pending", _pending)
	return cfg.save(QUEUE_PATH) == OK

func _run_id() -> String:
	var hex: String = Crypto.new().generate_random_bytes(16).hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20, 12)]

func enqueue(level_id: int, deaths: int, seconds: float) -> bool:
	if user_id.is_empty():
		return false
	var runs: Array = pending_runs()
	runs.append({"p_run_id": _run_id(), "p_level_id": level_id, "p_deaths": maxi(0, deaths), "p_seconds": maxf(0.0, seconds)})
	_pending[user_id] = runs
	return _save_queue()

func flush() -> Dictionary:
	if syncing or user_id.is_empty():
		return {"ok": false, "error": "Sync already running or not logged in."}
	syncing = true
	var uid: String = user_id
	var last_state: Variant = null
	last_sync_error = ""
	while user_id == uid and pending_count() > 0:
		var runs: Array = pending_runs()
		var run: Dictionary = runs[0]
		var result: Dictionary = await call_rpc("demonio_record_completion", run)
		if not result.get("ok", false):
			last_sync_error = str(result.get("error", "Sync failed."))
			break
		last_state = result.get("data")
		# Re-read the queue: gameplay may have appended more runs while awaiting HTTP.
		runs = pending_runs()
		if not runs.is_empty() and runs[0].get("p_run_id") == run.get("p_run_id"):
			runs.pop_front()
			_pending[uid] = runs
			if not _save_queue():
				last_sync_error = "Could not update local sync queue."
				break
	syncing = false
	return {"ok": last_sync_error.is_empty(), "data": last_state, "error": last_sync_error}
