<#
部署到 GitHub + 启用 GitHub Pages（PowerShell 脚本）

用法示例：
  打开 PowerShell 到本项目根目录后运行：
    .\deploy_github.ps1 -RepoName "my-repo-name"

说明：脚本会初始化 git（如果尚未初始化）、提交当前文件、尝试使用 gh CLI 创建仓库并推送；
如果没有 gh CLI，会输出需要运行的 git 命令以便手动完成。
#>

[CmdletBinding()]
param(
    [string]$RepoName = $(Read-Host '请输入 GitHub 仓库名 (例如: xiaoying-pink-world)')
)

function Write-Err($msg){ Write-Host $msg -ForegroundColor Red }
function Write-Ok($msg){ Write-Host $msg -ForegroundColor Green }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Err '未检测到 git，请先安装并重试： https://git-scm.com/downloads'
    exit 1
}

if (-not (Test-Path .git)) {
    git init
    Write-Ok '已初始化本地 git 仓库。'
}

git add .
try { git commit -m "Initial commit: deploy site" } catch { Write-Host '提交可能失败（例如已无变更），继续...' }

if (Get-Command gh -ErrorAction SilentlyContinue) {
    Write-Ok '检测到 gh (GitHub CLI)，尝试自动创建并推送仓库...'
    # 尝试获取当前用户，用于显示 Pages URL
    $user = (gh api user --jq .login) -replace '"','' 2>$null
    try {
        gh repo create $RepoName --public --source=. --remote=origin --push --confirm
        Write-Ok "仓库已创建并推送到 https://github.com/$user/$RepoName"
    } catch {
        Write-Err "使用 gh 创建仓库失败：$_"
        Write-Host '你可以手动创建空仓库然后把远端设置为 origin。'
        exit 1
    }

    # 创建 gh-pages 分支并推送（作为 Pages 源）
    git checkout -b gh-pages
    git push -u origin gh-pages
    git checkout main 2>$null || git checkout master 2>$null

    if ($user) {
        if ($RepoName -like "${user}.github.io") {
            Write-Ok "你的站点应可通过 https://$user.github.io/ 访问（数分钟生效）"
        } else {
            Write-Ok "你的站点应可通过 https://$user.github.io/$RepoName/ 访问（数分钟生效）"
        }
    } else {
        Write-Ok '仓库已推送，Pages 链接通常为: https://<你的用户名>.github.io/<仓库名>（数分钟生效）'
    }

    Write-Ok '完成。若需要在 GitHub Settings 中修改 Pages 源，请打开仓库设置进行调整。'
} else {
    Write-Host '未检测到 gh (GitHub CLI)。请按下面步骤手动完成：' -ForegroundColor Yellow
    Write-Host "1) 在 https://github.com/new 创建一个名为 '$RepoName' 的新仓库（请选择 Public）。"
    Write-Host "2) 在本地运行以下命令（替换为你的仓库 URL）："
    Write-Host ''
    Write-Host "git remote add origin https://github.com/<你的用户名>/$RepoName.git"
    Write-Host "git branch -M main"
    Write-Host "git push -u origin main"
    Write-Host ''
    Write-Host '3) 进入 GitHub 仓库 -> Settings -> Pages，选择 branch: main （或 gh-pages），然后保存以启用 Pages。'
    Write-Host ''
    Write-Ok '脚本已结束（未自动推送）。如需我生成一份包含你仓库名与用户名的具体命令，告诉我你的 GitHub 用户名即可。'
}
