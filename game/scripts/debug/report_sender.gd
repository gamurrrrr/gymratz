class_name ReportSender
extends Node
## Delivers a finished bug report. There are two places it can go:
##  1. Playing from a Codespace: saved into the project's feedback/inbox folder.
##  2. Playing from the public web link: opens a GitHub issue, already filled in.
## No passwords or keys are stored in the game for either one.

enum Result { SAVED, GITHUB_OPENED, GITHUB_NO_PICTURE, POPUP_BLOCKED, FAILED }

const NEW_ISSUE_URL := "https://github.com/gamurrrrr/gymratz/issues/new"
const MAX_URL_LENGTH := 7000  # GitHub refuses web addresses much longer than this

# Runs in the browser: copy the screenshot first (that needs this tab to be in
# front), then open GitHub in a new tab. Falls back to downloading the picture.
const OPEN_ISSUE_JS := """
(function (url, picture) {
	window.gymRatsReport = '';
	var bytes = Uint8Array.from(atob(picture), function (c) { return c.charCodeAt(0); });
	var blob = new Blob([bytes], { type: 'image/png' });
	var copied;
	try { copied = navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]); }
	catch (error) { copied = Promise.reject(error); }
	copied.then(function () { return true; }, function () {
		var link = document.createElement('a');
		link.href = URL.createObjectURL(blob);
		link.download = 'gym-rats-screenshot.png';
		link.click();
		return false;
	}).then(function (ok) {
		var tab = window.open(url, '_blank');
		if (tab) { tab.opener = null; }
		window.gymRatsReport = !tab ? 'blocked' : (ok ? 'copied' : 'downloaded');
	});
})(%s, %s);
"""

var _server_url := ""  # stays empty when there is no Codespace helper to talk to


func _ready() -> void:
	if not OS.has_feature("web"):
		return
	var page: String = JavaScriptBridge.eval("new URL('.', window.location.href).href", true)
	var answer := await _request(page + "api/feedback", HTTPClient.METHOD_GET)
	if answer.get("ok", false):
		_server_url = page + "api/feedback"


func send(title: String, markdown: String, picture: Image) -> Result:
	var png := Marshalls.raw_to_base64(picture.save_png_to_buffer())
	if _server_url:
		var body := JSON.stringify({"title": title, "markdown": markdown, "screenshot": png})
		var answer := await _request(_server_url, HTTPClient.METHOD_POST, body)
		return Result.SAVED if answer.get("ok", false) else Result.FAILED
	if OS.has_feature("web"):
		return await _open_github(title, markdown, png)
	return Result.FAILED


## Builds the GitHub link, trimming the end of the report if it would be too long.
static func issue_url(title: String, markdown: String) -> String:
	var url := NEW_ISSUE_URL + "?title=" + title.uri_encode() + "&body="
	var body := markdown
	while (url + body.uri_encode()).length() > MAX_URL_LENGTH:
		body = body.left(int(body.length() * 0.9))
	return url + body.uri_encode()


func _open_github(title: String, markdown: String, png: String) -> Result:
	var url := issue_url(title, "(Click here and press Ctrl+V to paste the screenshot)\n\n" + markdown)
	JavaScriptBridge.eval(OPEN_ISSUE_JS % [JSON.stringify(url), JSON.stringify(png)], true)
	for i in 50:  # wait up to 10 seconds, e.g. while the browser asks for permission
		await get_tree().create_timer(0.2, true, false, true).timeout
		match JavaScriptBridge.eval("window.gymRatsReport", true):
			"copied": return Result.GITHUB_OPENED
			"downloaded": return Result.GITHUB_NO_PICTURE
			"blocked": return Result.POPUP_BLOCKED
	return Result.FAILED


# Sends a web request and returns the JSON answer, or {} if anything went wrong.
func _request(url: String, method: HTTPClient.Method, body := "") -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = 15.0
	add_child(http)
	var answer := {}
	if http.request(url, ["Content-Type: application/json"], method, body) == OK:
		var response: Array = await http.request_completed
		if response[0] == HTTPRequest.RESULT_SUCCESS and response[1] == 200:
			var parser := JSON.new()  # unlike JSON.parse_string, stays quiet on non-JSON pages
			if parser.parse((response[3] as PackedByteArray).get_string_from_utf8()) == OK and parser.data is Dictionary:
				answer = parser.data
	http.queue_free()
	return answer
