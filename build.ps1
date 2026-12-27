<#
  Builds gInk for Windows (.NET Framework 3.5 / CLR 2.0).

  Usage:   powershell -ExecutionPolicy Bypass -File build.ps1 -Platform x64
           powershell -ExecutionPolicy Bypass -File build.ps1 -Platform x86 -Out C:\temp\gInk32

  Needs the .NET Framework 3.5 Windows feature (Control Panel > Programs > Turn Windows features on or off).
  No Visual Studio or SDK is required: only the compilers that ship with Windows.
#>
param(
    [ValidateSet('x86', 'x64')][string]$Platform = 'x86',
    [string]$Out
)
$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$src = Join-Path $root 'src'
$bin = Join-Path $root 'bin'
if (-not $Out) { $Out = Join-Path $root "dist\gInk-$Platform" }
# a relative -Out is relative to where the command was started, not to the src folder used during the build
$Out = [IO.Path]::GetFullPath($(if ([IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path (Get-Location).Path $Out }))

$fw = Join-Path $env:WINDIR 'Microsoft.NET\Framework'
$csc35 = Join-Path $fw 'v3.5\csc.exe'
$csc4 = Join-Path $fw 'v4.0.30319\csc.exe'
$fw2 = Join-Path $fw 'v2.0.50727'
if (-not (Test-Path $csc35) -or -not (Test-Path (Join-Path $fw2 'mscorlib.dll'))) {
    throw 'The .NET Framework 3.5 feature is not installed. Enable it in "Turn Windows features on or off" and run again.'
}

# System.Core 3.5 (reference assemblies, or the copy in the global assembly cache)
$systemCore = @(
    "${env:ProgramFiles(x86)}\Reference Assemblies\Microsoft\Framework\v3.5\System.Core.dll"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $systemCore) {
    $systemCore = Get-ChildItem (Join-Path $env:WINDIR 'assembly\GAC_MSIL\System.Core') -Recurse -Filter System.Core.dll -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -like '*3.5.0.0*' } | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $systemCore) { throw 'Could not find the .NET 3.5 System.Core.dll.' }

$work = Join-Path ([IO.Path]::GetTempPath()) ('gink-build-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null

try {
    # 1. form resources (.resx -> .resources) with a tool that runs on the 2.0 runtime,
    #    so the stored type names match what a .NET 3.5 program expects
    $toolSrc = Join-Path $work 'ResxToRes.cs'
    @'
using System;
using System.Collections;
using System.IO;
using System.Resources;
class P {
  static int Main(string[] a) {
    string resx = Path.GetFullPath(a[0]);
    using (ResXResourceReader r = new ResXResourceReader(resx)) {
      r.BasePath = Path.GetDirectoryName(resx);
      using (ResourceWriter w = new ResourceWriter(a[1])) {
        foreach (DictionaryEntry e in r) w.AddResource((string)e.Key, e.Value);
        w.Generate();
      }
    }
    return 0;
  }
}
'@ | Set-Content $toolSrc -Encoding ASCII
    $tool = Join-Path $work 'ResxToRes.exe'
    & $csc35 /nologo /target:exe /r:System.Windows.Forms.dll /r:System.Drawing.dll "/out:$tool" $toolSrc
    if ($LASTEXITCODE -ne 0) { throw 'Could not compile the resource tool.' }

    $map = [ordered]@{
        'FormAbout.resx'            = 'gInk.FormAbout.resources'
        'FormButtonHitter.resx'     = 'gInk.FormButtonHitter.resources'
        'FormDisplay.resx'          = 'gInk.FormDisplay.resources'
        'FormCollection.resx'       = 'gInk.FormCollection.resources'
        'FormOptions.resx'          = 'gInk.FormOptions.resources'
        'HotkeyInputBox.resx'       = 'gInk.HotkeyInputBox.resources'
        'Properties\Resources.resx' = 'gInk.Properties.Resources.resources'
        'Root.resx'                 = 'gInk.Root.resources'
    }
    $resArgs = @()
    Push-Location $src
    try {
        foreach ($k in $map.Keys) {
            $o = Join-Path $work $map[$k]
            & $tool $k $o
            if ($LASTEXITCODE -ne 0) { throw "Resource conversion failed: $k" }
            $resArgs += "/resource:$o,$($map[$k])"
        }

        # 2. program files: everything in bin (settings, languages, icons) except an old exe
        if (Test-Path $Out) { Remove-Item $Out -Recurse -Force }
        New-Item -ItemType Directory $Out | Out-Null
        Get-ChildItem $bin | Where-Object { $_.Name -notlike 'gInk*.exe' -and $_.Name -ne 'crash.txt' -and $_.Extension -ne '.pdb' } |
            Copy-Item -Destination $Out -Recurse
        Copy-Item (Join-Path $bin 'gInk.exe.config') $Out -Force

        # 3. compile (C# 4 compiler against the .NET 2.0 / 3.5 assemblies)
        $files = Get-ChildItem -Recurse -Filter *.cs | Select-Object -ExpandProperty FullName
        $cscArgs = @('/nologo', '/noconfig', '/nostdlib+', '/target:winexe', "/platform:$Platform", '/optimize+',
            "/out:$Out\gInk.exe", '/win32icon:icon_red.ico', '/win32manifest:gInk.exe.manifest',
            "/r:$fw2\mscorlib.dll", "/r:$fw2\System.dll", "/r:$systemCore", "/r:$fw2\System.Data.dll",
            "/r:$fw2\System.Drawing.dll", "/r:$fw2\System.Windows.Forms.dll", "/r:$fw2\System.Xml.dll",
            "/r:$src\Microsoft.Ink.dll")
        & $csc4 @cscArgs @resArgs @files
        if ($LASTEXITCODE -ne 0) { throw 'Compilation failed.' }
    }
    finally { Pop-Location }
}
finally {
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "Built gInk ($Platform) -> $Out"
