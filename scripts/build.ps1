# Builds dist\YAHCW.exe: a program without console, with its icon and version.
param([string]$Version = '2.0.0')
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    New-Item -ItemType Directory -Force dist | Out-Null
    & blood build --release --lto full -o dist\raw.exe
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
    if (-not (Test-Path assets\yahcw.ico)) { & blood run yahcw.icon.main; if ($LASTEXITCODE) { exit $LASTEXITCODE } }

    Add-Type -Namespace Yahcw -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern IntPtr BeginUpdateResourceW(string file, bool delete);
[DllImport("kernel32.dll", SetLastError = true)] public static extern bool UpdateResourceW(IntPtr h, IntPtr type, IntPtr name, ushort lang, byte[] data, uint size);
[DllImport("kernel32.dll", SetLastError = true)] public static extern bool EndUpdateResourceW(IntPtr h, bool discard);
'@
    # The subsystem goes from 3 (console) to 2 (windows).
    $exe = Join-Path $PWD 'dist\YAHCW.exe'
    $b = [IO.File]::ReadAllBytes((Join-Path $PWD 'dist\raw.exe'))
    $pe = [BitConverter]::ToInt32($b, 60)
    if ($b[$pe + 92] -ne 3) { throw 'unexpected subsystem' }
    $b[$pe + 92] = 2
    [IO.File]::WriteAllBytes($exe, $b)
    Remove-Item dist\raw.exe

    $h = [Yahcw.Res]::BeginUpdateResourceW($exe, $false)
    if ($h -eq [IntPtr]::Zero) { throw 'BeginUpdateResource failed' }
    function Add-Resource($type, $name, [byte[]]$data) { if (-not [Yahcw.Res]::UpdateResourceW($h, $type, $name, 0x409, $data, $data.Length)) { throw "UpdateResource $type failed" } }

    $ico = [IO.File]::ReadAllBytes((Join-Path $PWD 'assets\yahcw.ico'))
    $group = [Collections.Generic.List[byte]]::new([byte[]]$ico[0..5])
    for ($i = 0; $i -lt [BitConverter]::ToUInt16($ico, 4); $i++) {
        $e = 6 + 16 * $i
        $size = [BitConverter]::ToInt32($ico, $e + 8); $at = [BitConverter]::ToInt32($ico, $e + 12)
        Add-Resource 3 ($i + 1) ([byte[]]$ico[$at..($at + $size - 1)])
        $group.AddRange([byte[]]$ico[$e..($e + 11)]); $group.AddRange([BitConverter]::GetBytes([uint16]($i + 1)))
    }
    Add-Resource 14 1 $group.ToArray()

    function Node([string]$key, [byte[]]$value, [bool]$text, $children) {
        $d = [Collections.Generic.List[byte]]::new([byte[]](0, 0, 0, 0, 0, 0))
        $d.AddRange([Text.Encoding]::Unicode.GetBytes($key + "`0"))
        while ($d.Count % 4) { $d.Add(0) }
        if ($value) { $d.AddRange($value) }
        foreach ($c in $children) { while ($d.Count % 4) { $d.Add(0) }; $d.AddRange([byte[]]$c) }
        $n = if ($value) { if ($text) { $value.Length / 2 } else { $value.Length } } else { 0 }
        $r = $d.ToArray()
        [BitConverter]::GetBytes([uint16]$r.Length).CopyTo($r, 0); [BitConverter]::GetBytes([uint16]$n).CopyTo($r, 2); [BitConverter]::GetBytes([uint16][int]$text).CopyTo($r, 4)
        , $r
    }
    $v = $Version.Split('.') | ForEach-Object { [uint32]$_ }
    $ms = ($v[0] -shl 16) -bor $v[1]; $ls = $v[2] -shl 16
    $fixed = [byte[]](@(0xFEEF04BDL, 0x10000L, $ms, $ls, $ms, $ls, 0x3FL, 0L, 0x40004L, 1L, 0L, 0L, 0L) | ForEach-Object { [BitConverter]::GetBytes([uint32]$_) })
    $texts = foreach ($p in @(('FileDescription', 'YAHCW'), ('FileVersion', $Version), ('InternalName', 'yahcw'), ('OriginalFilename', 'YAHCW.exe'), ('ProductName', 'YAHCW'), ('ProductVersion', $Version))) {
        , (Node $p[0] ([Text.Encoding]::Unicode.GetBytes($p[1] + "`0")) $true @())
    }
    $table = Node '040904b0' $null $true $texts
    $info = Node 'StringFileInfo' $null $true @(, $table)
    $lang = Node 'Translation' ([byte[]](9, 4, 0xB0, 4)) $false @()
    $vars = Node 'VarFileInfo' $null $true @(, $lang)
    Add-Resource 16 1 (Node 'VS_VERSION_INFO' $fixed $false @($info, $vars))
    if (-not [Yahcw.Res]::EndUpdateResourceW($h, $false)) { throw 'EndUpdateResource failed' }
    'dist\YAHCW.exe  {0:N0} bytes' -f (Get-Item $exe).Length
} finally { Pop-Location }
