param(
    [string]$RepoName = "sever-green-checklist",
    [string]$Owner = "Barabulka88barab",
    [switch]$CreateIfMissing
)

$ErrorActionPreference = "Stop"
$remoteUrl = "https://github.com/$Owner/$RepoName.git"

if ($CreateIfMissing) {
    if (-not $env:GITHUB_TOKEN) {
        throw "Задай переменную окружения GITHUB_TOKEN (Fine-grained или Classic PAT с правом на репозитории)."
    }
    $headers = @{
        Authorization = "Bearer $env:GITHUB_TOKEN"
        Accept        = "application/vnd.github+json"
    }
    $body = @{ name = $RepoName; private = $false } | ConvertTo-Json
    try {
        Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" -Headers $headers -Body $body | Out-Null
        Write-Host "Репозиторий $Owner/$RepoName создан."
    } catch {
        if ($_.Exception.Response.StatusCode.value__ -ne 422) { throw }
        Write-Host "Репозиторий уже существует, продолжаем."
    }
}

git remote set-url origin $remoteUrl
git add .
$status = git status --porcelain
if ($status) {
    git commit -m "Update SEVER.GREEN checklist"
}
git branch -M main
git push -u origin main