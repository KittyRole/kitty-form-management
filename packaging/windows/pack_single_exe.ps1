<#
  Packs a Flutter Windows release folder (exe + *.dll + data\) into ONE
  portable .exe with Enigma Virtual Box. The DLLs and data files live in a
  virtual file system inside the exe; nothing is extracted to disk.

  Usage:
    pwsh packaging/windows/pack_single_exe.ps1 -SourceDir build\windows\x64\runner\Release -Output dist\app.exe
#>
param(
  [Parameter(Mandatory)] [string] $SourceDir,
  [Parameter(Mandatory)] [string] $Output,
  [string] $ExeName = 'kitty_form_management.exe'
)
$ErrorActionPreference = 'Stop'

$SourceDir = (Resolve-Path $SourceDir).Path
$Output = [System.IO.Path]::GetFullPath($Output)
$inputExe = Join-Path $SourceDir $ExeName
if (-not (Test-Path $inputExe)) { throw "Not found: $inputExe" }

function Esc([string] $s) { [System.Security.SecurityElement]::Escape($s) }

# Build the <Files> tree for a folder (Type 2 = file, Type 3 = folder).
function FolderXml([string] $dir, [bool] $isRoot) {
  $sb = New-Object System.Text.StringBuilder
  foreach ($item in Get-ChildItem -LiteralPath $dir | Sort-Object Name) {
    if ($isRoot -and $item.Name -eq $ExeName) { continue } # the host exe itself
    if ($item.PSIsContainer) {
      [void]$sb.Append(@"
<File><Type>3</Type><Name>$(Esc $item.Name)</Name><Action>0</Action><OverwriteDateTime>False</OverwriteDateTime><OverwriteAttributes>False</OverwriteAttributes><HideFromDialogs>0</HideFromDialogs><Files>$(FolderXml $item.FullName $false)</Files></File>
"@)
    } else {
      [void]$sb.Append(@"
<File><Type>2</Type><Name>$(Esc $item.Name)</Name><File>$(Esc $item.FullName)</File><ActiveX>False</ActiveX><ActiveXInstall>False</ActiveXInstall><Action>0</Action><OverwriteDateTime>False</OverwriteDateTime><OverwriteAttributes>False</OverwriteAttributes><PassCommandLine>False</PassCommandLine><HideFromDialogs>0</HideFromDialogs></File>
"@)
    }
  }
  $sb.ToString()
}

$project = @"
<?xml version="1.0" encoding="windows-1252"?>
<>
  <InputFile>$(Esc $inputExe)</InputFile>
  <OutputFile>$(Esc $Output)</OutputFile>
  <Files>
    <Enabled>True</Enabled>
    <DeleteExtractedOnExit>False</DeleteExtractedOnExit>
    <CompressFiles>True</CompressFiles>
    <Files>
      <File><Type>3</Type><Name>%DEFAULT FOLDER%</Name><Action>0</Action><OverwriteDateTime>False</OverwriteDateTime><OverwriteAttributes>False</OverwriteAttributes><HideFromDialogs>0</HideFromDialogs><Files>$(FolderXml $SourceDir $true)</Files></File>
    </Files>
  </Files>
  <Registries><Enabled>False</Enabled><Registries><Registry><Type>1</Type><Virtual>True</Virtual><Name>Classes</Name><ValueType>0</ValueType><Value/><Registries/></Registry></Registries></Registries>
  <Packaging><Enabled>False</Enabled></Packaging>
  <Options><ShareVirtualSystem>False</ShareVirtualSystem><MapExecutableWithTemporaryFile>True</MapExecutableWithTemporaryFile><TemporaryFileMask/><AllowRunningOfVirtualExeFiles>True</AllowRunningOfVirtualExeFiles><ProcessesOfAnyPlatforms>False</ProcessesOfAnyPlatforms></Options>
  <Storage><Files><Enabled>False</Enabled><Folder>%DEFAULT FOLDER%\</Folder><RandomFileNames>False</RandomFileNames><EncryptContent>False</EncryptContent></Files></Storage>
</>
"@

$evb = Join-Path ([System.IO.Path]::GetTempPath()) 'kfm_pack.evb'
[System.IO.File]::WriteAllText($evb, $project, [System.Text.Encoding]::GetEncoding(1252))

$console = Get-ChildItem -Path "${env:ProgramFiles(x86)}", "$env:ProgramFiles" -Recurse -Filter enigmavbconsole.exe -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $console) { throw 'enigmavbconsole.exe not found (choco install enigmavirtualbox)' }

New-Item -ItemType Directory -Force (Split-Path $Output) | Out-Null
& $console.FullName $evb
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Output)) { throw "Enigma Virtual Box failed ($LASTEXITCODE)" }
Write-Host "Packed: $Output ($([math]::Round((Get-Item $Output).Length / 1MB, 1)) MB)"
