# Read-only checks. Writes a throwaway config only in build/. Never pushes that config.
$ErrorActionPreference = 'Stop'
$ref = 'ljiugudlxckokjokgsag'
$root = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $root
$script:failed = 0
function Test-ReleaseRequirement([bool]$Ok, [string]$Name) {
    if ($Ok) { Write-Output "PASS $Name" }
    else { $script:failed += 1; Write-Output "BLOCKED $Name" }
}
$work=Join-Path (Get-Location) 'build/auth-probe'
New-Item -ItemType Directory -Force -Path (Join-Path $work 'supabase') | Out-Null
@'
project_id = "skillbridge-ai"
[auth]
site_url = "https://check.invalid"
additional_redirect_urls = ["https://check.invalid"]
enable_signup = false
minimum_password_length = 31
[auth.email]
enabled = false
enable_confirmations = false
otp_length = 9
[auth.email.smtp]
enabled = true
host = "check.invalid"
port = 465
user = "check"
pass = "never-used"
admin_email = "admin@check.invalid"
sender_name = "check"
'@ | Set-Content -Encoding ascii (Join-Path $work 'supabase/config.toml')
$cfg=supabase config pull --workdir "$work" --dry-run --remote=$ref --output-format json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or !$cfg.dry_run) {throw 'Cannot inspect Auth config'}
$remote = @{}
foreach ($item in $cfg.changes) {$remote[($item.path -join '.')] = $item.remote}
$site=[string]$remote['auth.site_url']
Test-ReleaseRequirement ($site -match '^https://[^/?#]+' -and $site -notmatch 'localhost|\.invalid|127\.0\.0\.1') 'HTTPS site URL'
Test-ReleaseRequirement ($site.StartsWith('https://') -and $remote['auth.additional_redirect_urls'] -contains ($site.TrimEnd('/')+'/')) 'Exact web redirect URL'
$key = Get-Content -LiteralPath '.env' | Where-Object { $_ -match '^SUPABASE_PUBLISHABLE_KEY=sb_publishable_[A-Za-z0-9_-]+$' } | Select-Object -First 1
if (!$key) { throw 'Publishable key missing' }
$settings = Invoke-RestMethod -Method Get -Uri "https://$ref.supabase.co/auth/v1/settings" -Headers @{apikey=$key.Split('=')[1]} -TimeoutSec 15
Test-ReleaseRequirement ($remote['auth.enable_signup'] -eq $true -and $settings.external.email -eq $true -and $settings.disable_signup -eq $false -and $settings.mailer_autoconfirm -eq $false -and $remote['auth.email.enable_confirmations'] -eq $true) 'Email registration and confirmation'
Test-ReleaseRequirement ($remote['auth.email.otp_length'] -eq 8) 'Eight digit OTP'
Test-ReleaseRequirement ($remote['auth.minimum_password_length'] -ge 8) 'Minimum password length 8'
Test-ReleaseRequirement ($remote['auth.email.smtp.enabled'] -ne $false -and $remote.ContainsKey('auth.email.smtp.host')) 'Custom SMTP configured'
$fn=supabase functions list --remote=$ref -o json | ConvertFrom-Json
if($LASTEXITCODE -ne 0){throw 'Cannot read Edge Functions'}
foreach ($name in @('career-agent','agent-action','skill-analysis','application-status','ai-health')) {
  Test-ReleaseRequirement (@($fn | Where-Object {$_.slug -eq $name -and $_.status -eq 'ACTIVE' -and $_.verify_jwt}).Count -eq 1) "$name active with JWT"
}
$sql=@'
select
  not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public' and c.relkind in ('r','p') and not c.relrowsecurity) as public_rls,
  exists(select 1 from storage.buckets where id='private-documents' and public=false and file_size_limit<=20971520) as cv_private,
  exists(select 1 from public.opportunities where source_name<>'DEMO-AUDIT' and status='published'
    and source_url like 'https://%' and published_at<=now() and (expires_at is null or expires_at>now())) as catalog,
  (select count(*) from pg_proc where pronamespace='public'::regnamespace
    and proname in ('save_agent_turn','decide_action','record_application','store_analysis','consume_ai_rate_limit')
    and not has_function_privilege('anon',oid,'execute') and not has_function_privilege('authenticated',oid,'execute')
    and has_function_privilege('service_role',oid,'execute'))=5 as restricted_rpcs;
'@
$res=supabase db query --remote=$ref --read-only $sql -o json | ConvertFrom-Json
if($LASTEXITCODE -ne 0){throw 'Cannot read DB readiness'}
foreach ($key in @('public_rls','cv_private','restricted_rpcs','catalog')) {
  Test-ReleaseRequirement ($res.rows[0].$key -eq $true) $key
}
if($script:failed -gt 0){Write-Output "Not ready for public traffic. $script:failed checks blocked.";exit 1}
Write-Output 'Infrastructure checks passed. Verify Auth templates, email delivery and real device flows separately.'
