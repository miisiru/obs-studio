-- 리플레이 버퍼: 저장 후 중단
-- OBS 기본 "리플레이 버퍼 중단"은 버퍼를 저장하지 않고 버린다.
-- 이 스크립트는 저장을 요청하고, 파일 쓰기가 끝난 뒤(REPLAY_BUFFER_SAVED) 버퍼를 중단한다.

obs = obslua

local HOTKEY_NAME = "replay_buffer_save_and_stop"
local hotkey_id = obs.OBS_INVALID_HOTKEY_ID
local stop_after_save = false

local function save_and_stop()
	if not obs.obs_frontend_replay_buffer_active() then
		obs.script_log(obs.LOG_INFO, "리플레이 버퍼가 켜져 있지 않습니다.")
		return
	end
	if stop_after_save then
		return -- 이미 저장 중
	end
	stop_after_save = true
	obs.obs_frontend_replay_buffer_save()
end

local function on_event(event)
	if event == obs.OBS_FRONTEND_EVENT_REPLAY_BUFFER_SAVED and stop_after_save then
		stop_after_save = false
		obs.obs_frontend_replay_buffer_stop()
	elseif event == obs.OBS_FRONTEND_EVENT_REPLAY_BUFFER_STOPPED then
		stop_after_save = false
	end
end

local function on_hotkey(pressed)
	if pressed then
		save_and_stop()
	end
end

function script_description()
	return "리플레이 버퍼를 <b>저장한 뒤 중단</b>합니다.<br>" ..
		"설정 → 단축키에서 \"리플레이 저장 후 중단\"에 키를 지정하거나, 아래 버튼을 누르세요."
end

function script_properties()
	local props = obs.obs_properties_create()
	obs.obs_properties_add_button(props, "save_and_stop", "리플레이 저장 후 중단", function()
		save_and_stop()
		return false
	end)
	return props
end

function script_load(settings)
	hotkey_id = obs.obs_hotkey_register_frontend(HOTKEY_NAME, "리플레이 저장 후 중단", on_hotkey)
	local saved = obs.obs_data_get_array(settings, HOTKEY_NAME)
	obs.obs_hotkey_load(hotkey_id, saved)
	obs.obs_data_array_release(saved)
	obs.obs_frontend_add_event_callback(on_event)
end

function script_save(settings)
	local saved = obs.obs_hotkey_save(hotkey_id)
	obs.obs_data_set_array(settings, HOTKEY_NAME, saved)
	obs.obs_data_array_release(saved)
end
