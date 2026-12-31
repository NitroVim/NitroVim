$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$script:RepoUrl = if ($env:NITROVIM_REPO_URL) {
    $env:NITROVIM_REPO_URL
} else {
    'https://github.com/NitroVim/NitroVim.git'
}
$script:ConfigDir = Join-Path $env:LOCALAPPDATA 'nvim'
$script:PackageManager = $null

$script:WingetIds = @{
    git       = 'Git.Git'
    ripgrep   = 'BurntSushi.ripgrep.MSVC'
    fd        = 'sharkdp.fd'
    node      = 'OpenJS.NodeJS.LTS'
    cc        = 'LLVM.LLVM'
    lazygit   = 'jesseduffield.lazygit'
    neovim    = 'Neovim.Neovim'
}

$script:ChocoPackages = @{
    git     = 'git'
    ripgrep = 'ripgrep'
    fd      = 'fd'
    node    = 'nodejs-lts'
    cc      = 'llvm'
    lazygit = 'lazygit'
    neovim  = 'neovim'
}

$script:ScoopPackages = @{
    git     = 'git'
    ripgrep = 'ripgrep'
    fd      = 'fd'
    node    = 'nodejs-lts'
    cc      = 'llvm'
    lazygit = 'lazygit'
    neovim  = 'neovim'
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Fail {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
    throw $Message
}

function Get-PackageManager {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        return 'winget'
    }
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        return 'choco'
    }
    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        return 'scoop'
    }
    return $null
}

function Update-SessionPath {
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $currentPath = $env:Path
    $parts = New-Object System.Collections.Generic.List[string]

    foreach ($block in @($machinePath, $userPath, $currentPath)) {
        if (-not $block) {
            continue
        }
        foreach ($entry in $block.Split(';')) {
            if ($entry -and -not $parts.Contains($entry)) {
                $parts.Add($entry)
            }
        }
    }

    $env:Path = ($parts -join ';')
}

function Test-CommandsInstalled {
    param([string[]]$Commands)

    foreach ($command in $Commands) {
        if (Get-Command $command -ErrorAction SilentlyContinue) {
            return $true
        }
    }
    return $false
}

function Invoke-PackageInstall {
    param([string]$Tool)

    if (-not $script:PackageManager) {
        Write-Warn "No supported package manager found; cannot install $Tool automatically."
        return $false
    }

    try {
        $exitCode = 0

        switch ($script:PackageManager) {
            'winget' {
                $id = $script:WingetIds[$Tool]
                if (-not $id) {
                    Write-Warn "No winget package mapping exists for $Tool."
                    return $false
                }
                & winget install --id $id --exact --source winget --accept-package-agreements --accept-source-agreements --silent | Out-Null
                $exitCode = $LASTEXITCODE
            }
            'choco' {
                $package = $script:ChocoPackages[$Tool]
                if (-not $package) {
                    Write-Warn "No Chocolatey package mapping exists for $Tool."
                    return $false
                }
                & choco install $package -y --no-progress | Out-Null
                $exitCode = $LASTEXITCODE
            }
            'scoop' {
                $package = $script:ScoopPackages[$Tool]
                if (-not $package) {
                    Write-Warn "No Scoop package mapping exists for $Tool."
                    return $false
                }
                & scoop install $package | Out-Null
                $exitCode = $LASTEXITCODE
            }
        }

        Update-SessionPath
        if ($exitCode -ne 0) {
            Write-Warn "Package manager exited with code $exitCode while installing $Tool."
            return $false
        }
        return $true
    } catch {
        Write-Warn "Failed to install $Tool`: $($_.Exception.Message)"
        return $false
    }
}

function Install-Tool {
    param(
        [string]$Tool,
        [string]$DisplayName,
        [string[]]$Commands
    )

    if (Test-CommandsInstalled $Commands) {
        Write-Ok "$DisplayName is already installed."
        return $true
    }

    Write-Info "Installing $DisplayName..."
    [void](Invoke-PackageInstall -Tool $Tool)

    if (Test-CommandsInstalled $Commands) {
        Write-Ok "$DisplayName installed successfully."
        return $true
    }

    Write-Warn "$DisplayName could not be installed automatically."
    return $false
}

function Get-NvimVersion {
    $command = Get-Command nvim -ErrorAction SilentlyContinue
    if (-not $command) {
        return $null
    }

    try {
        $line = & $command.Source --version 2>$null | Select-Object -First 1
        if ($line -and ($line -match 'NVIM v?(\d+)\.(\d+)')) {
            return [version]::new([int]$Matches[1], [int]$Matches[2])
        }
    } catch {
        return $null
    }

    return $null
}

function Test-NeovimVersionOk {
    $version = Get-NvimVersion
    return ($null -ne $version -and $version -ge [version]'0.12')
}

function Install-NeovimRelease {
    $url = 'https://github.com/neovim/neovim/releases/latest/download/nvim-win64.zip'
    $tempDir = Join-Path $env:TEMP ('nitrovim-nvim-' + [guid]::NewGuid().ToString('N'))
    $zip = Join-Path $tempDir 'nvim-win64.zip'
    $extractDir = Join-Path $tempDir 'extract'
    $installDir = Join-Path $env:LOCALAPPDATA 'Programs\Neovim'

    try {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        Write-Info 'Downloading Neovim release...'
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        Expand-Archive -LiteralPath $zip -DestinationPath $extractDir -Force

        $nvimExe = Get-ChildItem -LiteralPath $extractDir -Recurse -Filter 'nvim.exe' -File | Select-Object -First 1
        if (-not $nvimExe) {
            throw 'Downloaded Neovim archive did not contain nvim.exe.'
        }

        $binDir = Split-Path -Path $nvimExe.FullName -Parent
        $rootDir = Split-Path -Path $binDir -Parent
        $parentDir = Split-Path -Path $installDir -Parent
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null

        if (Test-Path -LiteralPath $installDir) {
            Remove-Item -LiteralPath $installDir -Recurse -Force
        }
        Move-Item -LiteralPath $rootDir -Destination $installDir

        $targetBin = Join-Path $installDir 'bin'
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        if (-not $userPath) {
            $userPath = ''
        }
        if ($userPath.Split(';') -notcontains $targetBin) {
            if ($userPath) {
                [Environment]::SetEnvironmentVariable('Path', "$userPath;$targetBin", 'User')
            } else {
                [Environment]::SetEnvironmentVariable('Path', $targetBin, 'User')
            }
        }

        $env:Path = "$targetBin;$env:Path"
        $newNvim = Join-Path $targetBin 'nvim.exe'
        $line = & $newNvim --version 2>$null | Select-Object -First 1
        if ($line -and ($line -match 'NVIM v?(\d+)\.(\d+)')) {
            $version = [version]::new([int]$Matches[1], [int]$Matches[2])
            if ($version -ge [version]'0.12') {
                return $true
            }
        }

        return $false
    } catch {
        Write-Warn "Failed to install Neovim release: $($_.Exception.Message)"
        return $false
    } finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Install-NerdFont {
    $fontKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'

    foreach ($key in @($fontKey, 'HKLM:\Software\Microsoft\Windows NT\CurrentVersion\Fonts')) {
        if (Test-Path -LiteralPath $key) {
            $properties = Get-ItemProperty -LiteralPath $key
            foreach ($property in $properties.PSObject.Properties) {
                if ($property.Name -match 'JetBrainsMono.*Nerd ?Font') {
                    Write-Ok 'JetBrainsMono Nerd Font is already installed.'
                    return
                }
            }
        }
    }

    $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $targetDir = Join-Path $fontDir 'JetBrainsMonoNerdFont'
    $tempDir = Join-Path $env:TEMP ('nitrovim-font-' + [guid]::NewGuid().ToString('N'))

    try {
        $fonts = @()
        if (Test-Path -LiteralPath $targetDir) {
            $fonts = @(Get-ChildItem -LiteralPath $targetDir -Recurse -Filter '*.ttf' -File)
        }

        if ($fonts.Count -eq 0) {
            $url = 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip'
            $zip = Join-Path $tempDir 'JetBrainsMono.zip'
            $extractDir = Join-Path $tempDir 'extract'

            New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
            Write-Info 'Downloading JetBrainsMono Nerd Font...'
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
            Expand-Archive -LiteralPath $zip -DestinationPath $extractDir -Force

            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            Get-ChildItem -LiteralPath $extractDir | Copy-Item -Destination $targetDir -Recurse -Force
            $fonts = @(Get-ChildItem -LiteralPath $targetDir -Recurse -Filter '*.ttf' -File)
        }

        if ($fonts.Count -eq 0) {
            Write-Warn 'JetBrainsMono Nerd Font could not be installed. Download it from https://www.nerdfonts.com/font-downloads.'
            return
        }

        if (-not (Test-Path -LiteralPath $fontKey)) {
            New-Item -Path $fontKey -Force | Out-Null
        }

        foreach ($font in $fonts) {
            $entryName = $font.BaseName + ' (TrueType)'
            New-ItemProperty -LiteralPath $fontKey -Name $entryName -Value $font.FullName -PropertyType String -Force | Out-Null
        }

        Write-Ok "JetBrainsMono Nerd Font installed to $targetDir. Select it in your terminal settings."
    } catch {
        Write-Warn "Failed to install JetBrainsMono Nerd Font: $($_.Exception.Message)"
    } finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Assert-ConfigTargetAvailable {
    if (-not (Test-Path -LiteralPath $script:ConfigDir)) {
        return
    }

    $item = Get-Item -LiteralPath $script:ConfigDir -Force
    $isLink = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
    $existing = Get-ChildItem -LiteralPath $script:ConfigDir -Force | Select-Object -First 1

    if (-not $item.PSIsContainer -or $isLink -or $existing) {
        Fail "$($script:ConfigDir) already exists. Back it up or move it before installing."
    }

    Remove-Item -LiteralPath $script:ConfigDir -Force
}

function Install-NitroVimConfig {
    $tempDir = Join-Path $env:TEMP ('nitrovim-config-' + [guid]::NewGuid().ToString('N'))
    $cloneDir = Join-Path $tempDir 'NitroVim'

    try {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

        Write-Info 'Cloning NitroVim...'
        & git clone --quiet $script:RepoUrl $cloneDir
        if ($LASTEXITCODE -ne 0) {
            throw 'Failed to clone the NitroVim repository.'
        }

        if (-not (Test-Path -LiteralPath (Join-Path $cloneDir 'init.lua'))) {
            throw 'Cloned repository does not look like NitroVim.'
        }
        if (-not (Test-Path -LiteralPath (Join-Path $cloneDir '.git'))) {
            throw 'Cloned repository does not contain a .git directory.'
        }

        $parentDir = Split-Path -Path $script:ConfigDir -Parent
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null

        if (Test-Path -LiteralPath $script:ConfigDir) {
            Remove-Item -LiteralPath $script:ConfigDir -Force
        }

        Move-Item -LiteralPath $cloneDir -Destination $script:ConfigDir
    } finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

Assert-ConfigTargetAvailable

$script:PackageManager = Get-PackageManager
if ($script:PackageManager) {
    Write-Info "Detected package manager: $($script:PackageManager)"
} else {
    Write-Warn 'No supported package manager (winget, Chocolatey, or Scoop) was found. Missing tools must be installed manually.'
}

if (-not (Install-Tool -Tool 'git' -DisplayName 'Git' -Commands @('git'))) {
    Fail 'Git is required but could not be installed automatically.'
}

if (-not (Install-Tool -Tool 'ripgrep' -DisplayName 'ripgrep' -Commands @('rg'))) {
    Fail 'ripgrep is required but could not be installed automatically.'
}

if (Test-NeovimVersionOk) {
    Write-Ok "Neovim $(Get-NvimVersion) is already installed."
} else {
    $existingVersion = Get-NvimVersion
    if ($existingVersion) {
        Write-Warn "Neovim $existingVersion is older than 0.12. Attempting an upgrade."
    }

    [void](Invoke-PackageInstall -Tool 'neovim')

    if (-not (Test-NeovimVersionOk)) {
        Write-Info 'Installing Neovim 0.12+ from the official release...'
        if (-not (Install-NeovimRelease)) {
            Fail 'Neovim >= 0.12 is required. Install a newer Neovim and rerun.'
        }
    }

    if (-not (Test-NeovimVersionOk)) {
        Fail 'Neovim >= 0.12 could not be verified after installation.'
    }
    Write-Ok "Neovim $(Get-NvimVersion) installed successfully."
}

if (-not (Install-Tool -Tool 'fd' -DisplayName 'fd' -Commands @('fd'))) {
    Write-Warn 'fd was not installed. Telescope file finding may be slower.'
}

if (-not (Install-Tool -Tool 'node' -DisplayName 'Node.js' -Commands @('node'))) {
    Write-Warn 'Node.js was not installed. Some language servers may be unavailable.'
}

if (-not (Install-Tool -Tool 'cc' -DisplayName 'C compiler' -Commands @('cl', 'gcc', 'clang', 'cc'))) {
    Write-Warn 'A C compiler was not installed. Some Treesitter parsers may fail to build.'
}

if (-not (Test-CommandsInstalled @('tree-sitter.cmd', 'tree-sitter'))) {
    if (Test-CommandsInstalled @('npm.cmd', 'npm')) {
        Write-Info 'Installing tree-sitter CLI with npm...'
        try {
            if (Get-Command npm.cmd -ErrorAction SilentlyContinue) {
                & npm.cmd install --global tree-sitter-cli | Out-Null
            } else {
                & npm install --global tree-sitter-cli | Out-Null
            }
            Update-SessionPath
        } catch {
            Write-Warn "npm could not install the tree-sitter CLI: $($_.Exception.Message)"
        }
    }

    if (Test-CommandsInstalled @('tree-sitter.cmd', 'tree-sitter')) {
        Write-Ok 'tree-sitter CLI installed successfully.'
    } else {
        Write-Warn 'tree-sitter CLI was not installed. Treesitter may still work for prebuilt parsers.'
    }
} else {
    Write-Ok 'tree-sitter CLI is already installed.'
}

if (-not (Install-Tool -Tool 'lazygit' -DisplayName 'Lazygit' -Commands @('lazygit'))) {
    Write-Warn 'Lazygit was not installed. Git integration will be unavailable (optional).'
}

Install-NerdFont
Install-NitroVimConfig

Write-Ok 'NitroVim installed successfully.'
Write-Host ''
Write-Info 'Restart your terminal, then start Neovim with: nvim'
Write-Info 'First launch may download plugins and language servers.'
