{
  config,
  lib,
  pkgs,
  ...
}:
{
  age.secrets.claude-cookie.file = lib.my.toSecretFile "claude-cookie";
  home.file.".claude/claude-usage.sh".source = pkgs.writeShellScript "claude-usage" ''
    "${lib.getExe pkgs.curl}" -s 'https://claude.ai/api/organizations/f62ef504-16d1-419a-a035-8ad8645526bd/usage?via=plan' \
      --compressed \
      -H 'User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:161.0) Gecko/20100101 Firefox/161.0' \
      -H 'Accept: */*' \
      -H 'Accept-Language: en-US,en;q=0.9' \
      -H 'Accept-Encoding: gzip, deflate, br, zstd' \
      -H 'Referer: https://claude.ai/' \
      -H 'anthropic-anonymous-id: claudeai.v1.68913269-a9e4-4c61-b8cc-8e1f52fa146c' \
      -H 'anthropic-client-build: 1796032044' \
      -H 'anthropic-client-capabilities: mfa_sms_v1, mfa_email_v1, plugin_reach_v2, saved_notice_line_v1, greeting_timed_line_v1, tawny_sandpiper_v1' \
      -H 'anthropic-client-platform: web_claude_ai' \
      -H 'anthropic-client-sha: d56131eb87925d08e038d9251ed94d6530d90651' \
      -H 'anthropic-client-version: 1.0.0' \
      -H 'anthropic-device-id: b5ad026b-6415-4c76-81a2-c9b1a6a6bfde' \
      -H 'cache-control: no-cache' \
      -H 'content-type: application/json' \
      -H 'pragma: no-cache' \
      -H 'x-activity-session-id: 79cd14da-6c7c-4b18-b696-14029de43039' \
      -H 'Alt-Used: claude.ai' \
      -H 'Connection: keep-alive' \
      -H @"${config.age.secrets.claude-cookie.path}" \
      -H 'Sec-Fetch-Dest: empty' \
      -H 'Sec-Fetch-Mode: cors' \
      -H 'Sec-Fetch-Site: same-origin' \
      -H 'Priority: u=4' \
      | "${lib.getExe pkgs.jq}" -r '
        (
          .spend.used.amount_minor
          / pow(10; .spend.used.exponent)
          | tostring
        )
        + " / "
        + (
          .spend.limit.amount_minor
          / pow(10; .spend.limit.exponent)
          | tostring
        )
      '
  '';
}
