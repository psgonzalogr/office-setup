# Pruebas del motor del instalador (Pester 5, Windows PowerShell 5.1).
# Cargan office.ps1 en modo biblioteca: no abre ventanas ni pide permisos.

BeforeAll {
    $env:SAFETECH_OFFICE_MODE = 'lib'
    $text = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\office.ps1'), [Text.Encoding]::UTF8)
    . ([scriptblock]::Create($text))
    $ErrorActionPreference = 'Stop'
}

AfterAll {
    Remove-Item Env:\SAFETECH_OFFICE_MODE -ErrorAction SilentlyContinue
}

Describe 'Productos' {
    It 'Office 2024 usa ProPlus2024Volume y el canal PerpetualVL2024' {
        $p = Get-StProduct '2024'
        $p.OdtId | Should -Be 'ProPlus2024Volume'
        $p.Channel | Should -Be 'PerpetualVL2024'
        $p.NeedsKey | Should -BeTrue
    }
    It 'Office 2021 usa ProPlus2021Retail' {
        (Get-StProduct '2021').OdtId | Should -Be 'ProPlus2021Retail'
    }
    It 'Microsoft 365 no pide clave' {
        $p = Get-StProduct '365'
        $p.OdtId | Should -Be 'O365ProPlusRetail'
        $p.NeedsKey | Should -BeFalse
    }
    It 'Un producto desconocido falla' {
        { Get-StProduct '2019' } | Should -Throw
    }
}

Describe 'Clave de producto' {
    It 'Agrega guiones y mayúsculas' {
        Format-StProductKey 'abcde12345fghij67890klmno' | Should -BeExactly 'ABCDE-12345-FGHIJ-67890-KLMNO'
    }
    It 'Ignora espacios y guiones mal puestos y corta en 25 caracteres' {
        Format-StProductKey ' ab-cde 12345-FGHIJ67890KLMNOXYZ' | Should -BeExactly 'ABCDE-12345-FGHIJ-67890-KLMNO'
    }
    It 'Formatea claves incompletas' {
        Format-StProductKey 'abcde1' | Should -BeExactly 'ABCDE-1'
        Format-StProductKey '' | Should -BeExactly ''
    }
    It 'Valida solo claves completas' {
        Test-StProductKey 'ABCDE-12345-FGHIJ-67890-KLMNO' | Should -BeTrue
        Test-StProductKey 'ABCDE-12345-FGHIJ-67890-KLMN' | Should -BeFalse
        Test-StProductKey 'abcde-12345-fghij-67890-klmno' | Should -BeFalse
    }
    It 'Obtiene los últimos 5 caracteres' {
        Get-StKeyLast5 'ABCDE-12345-FGHIJ-67890-KLMNO' | Should -BeExactly 'KLMNO'
    }
}

Describe 'Código de activación SafeTech' {
    It 'Normaliza distintas formas de escribirlo' {
        ConvertTo-StAccessCode 'st-ab12cd' | Should -BeExactly 'ST-AB12CD'
        ConvertTo-StAccessCode 'ST AB12CD' | Should -BeExactly 'ST-AB12CD'
        ConvertTo-StAccessCode 'AB12CD' | Should -BeExactly 'ST-AB12CD'
        ConvertTo-StAccessCode 'ST-ST1234' | Should -BeExactly 'ST-ST1234'
    }
    It 'Rechaza códigos incompletos' {
        ConvertTo-StAccessCode 'ST-AB1' | Should -BeNullOrEmpty
        ConvertTo-StAccessCode '' | Should -BeNullOrEmpty
    }
    It 'Valida el formato' {
        Test-StAccessCode 'ST-AB12CD' | Should -BeTrue
        Test-StAccessCode 'ST-AB12C' | Should -BeFalse
    }
}

Describe 'Ocultar datos sensibles en los registros' {
    It 'Oculta la clave salvo los últimos 5 caracteres' {
        Hide-StSecret '/inpkey:ABCDE-12345-FGHIJ-67890-KLMNO' | Should -BeExactly '/inpkey:XXXXX-XXXXX-XXXXX-XXXXX-KLMNO'
    }
    It 'Oculta parte del código ST' {
        Hide-StSecret 'codigo ST-AB12CD usado' | Should -BeExactly 'codigo ST-AB**** usado'
    }
}

Describe 'Lectura de OSPP.VBS' {
    BeforeAll {
        $dstatus = @'
---Processing--------------------------
---------------------------------------
SKU ID: 11111111-2222-3333-4444-555555555555
LICENSE NAME: Office 24, Office24ProPlus2024VL_MAK_AE edition
LICENSE DESCRIPTION: Office 24, VOLUME_MAK channel
LICENSE STATUS:  ---NOTIFICATIONS---
ERROR CODE: 0xC004F056
Last 5 characters of installed product key: KLMNO
---------------------------------------
SKU ID: 66666666-7777-8888-9999-000000000000
LICENSE NAME: Office 24, Office24ProPlus2024VL_KMS_Client_AE edition
LICENSE DESCRIPTION: Office 24, VOLUME_KMSCLIENT channel
LICENSE STATUS:  ---LICENSED---
Last 5 characters of installed product key: 2YT43
---------------------------------------
---Exiting-----------------------------
'@
        $dinstid = @'
---Processing--------------------------
---------------------------------------
Installation ID for: Office 24, Office24ProPlus2024VL_MAK_AE edition: 123456712345671234567123456712345671234567123456712345671234567
---------------------------------------
---Exiting-----------------------------
'@
    }
    It 'Separa cada licencia con su estado y clave' {
        $l = @(ConvertFrom-StOsppStatus $dstatus)
        $l.Count | Should -Be 2
        $l[0].Name | Should -BeExactly 'Office 24, Office24ProPlus2024VL_MAK_AE edition'
        $l[0].Status | Should -BeExactly 'NOTIFICATIONS'
        $l[0].Last5 | Should -BeExactly 'KLMNO'
        $l[1].Status | Should -BeExactly 'LICENSED'
    }
    It 'Devuelve una lista con dos licencias sin anidarla' {
        @(ConvertFrom-StOsppStatus ($dstatus + "`n" + $dstatus)).Count | Should -Be 4
    }
    It 'Devuelve una lista vacía si no hay licencias' {
        @(ConvertFrom-StOsppStatus "---Processing---`n---Exiting---").Count | Should -Be 0
    }
    It 'Reconoce los estados activados' {
        Test-StLicensedStatus 'LICENSED' | Should -BeTrue
        Test-StLicensedStatus 'UNLICENSED' | Should -BeFalse
        Test-StLicensedStatus 'NOTIFICATIONS' | Should -BeFalse
        Test-StLicensedStatus 'OOB_GRACE' | Should -BeFalse
        Test-StLicensedStatus '' | Should -BeFalse
    }
    It 'Lee el ID de instalación y su licencia' {
        $i = @(ConvertFrom-StOsppIid $dinstid)
        $i.Count | Should -Be 1
        $i[0].Name | Should -BeExactly 'Office 24, Office24ProPlus2024VL_MAK_AE edition'
        $i[0].Iid.Length | Should -Be 63
    }
    It 'Encuentra un ID de instalación aunque cambie el formato' {
        $i = @(ConvertFrom-StOsppIid ('ID: ' + ('9' * 54)))
        $i[0].Iid | Should -BeExactly ('9' * 54)
    }
    It 'Extrae el código de error' {
        Get-StErrorCode 'ERROR CODE: 0xc004f069 algo' | Should -BeExactly '0xC004F069'
        Get-StErrorCode 'sin error' | Should -BeNullOrEmpty
    }
    It 'Reconoce el éxito de OSPP' {
        Test-StOsppSuccess '<Product activation successful>' | Should -BeTrue
        Test-StOsppSuccess 'ERROR CODE: 0xC004F04D' | Should -BeFalse
    }
    It 'Tiene mensajes en español para los errores conocidos' {
        Get-StOsppMessage '0xC004C060' | Should -Match 'bloqueada'
        Get-StOsppMessage '0x12345678' | Should -Match '0x12345678'
    }
}

Describe 'Elegir el ID de instalación correcto' {
    BeforeAll {
        $script:fakeStatus = @'
---------------------------------------
LICENSE NAME: Office 24, Office24ProPlus2024VL_KMS_Client_AE edition
LICENSE STATUS:  ---OOB_GRACE---
Last 5 characters of installed product key: 2YT43
---------------------------------------
LICENSE NAME: Office 24, Office24ProPlus2024VL_MAK_AE edition
LICENSE STATUS:  ---NOTIFICATIONS---
Last 5 characters of installed product key: KLMNO
---------------------------------------
'@
        $script:fakeIid = @'
---------------------------------------
Installation ID for: Office 24, Office24ProPlus2024VL_KMS_Client_AE edition: 111111111111111111111111111111111111111111111111111111111111111
---------------------------------------
Installation ID for: Office 24, Office24ProPlus2024VL_MAK_AE edition: 222222222222222222222222222222222222222222222222222222222222222
---------------------------------------
'@
    }
    It 'Devuelve solo el ID de la licencia de la clave del cliente' {
        Mock Invoke-StOspp { $script:fakeStatus } -ParameterFilter { $Arguments -contains '/dstatus' }
        Mock Invoke-StOspp { $script:fakeIid } -ParameterFilter { $Arguments -contains '/dinstid' }
        $iid = Get-StInstallationId -ProductId '2024' -Key 'ABCDE-12345-FGHIJ-67890-KLMNO'
        $iid | Should -BeOfType [string]
        $iid | Should -BeExactly ('2' * 63)
    }
    It 'Falla con un mensaje claro si Office no entrega el ID' {
        Mock Invoke-StOspp { $script:fakeStatus } -ParameterFilter { $Arguments -contains '/dstatus' }
        Mock Invoke-StOspp { '---Exiting---' } -ParameterFilter { $Arguments -contains '/dinstid' }
        { Get-StInstallationId -ProductId '2024' -Key 'ABCDE-12345-FGHIJ-67890-KLMNO' } | Should -Throw '*ID de instalaci*'
    }
}

Describe 'Configuración de ODT' {
    It 'Genera un XML válido para cada producto' {
        foreach ($id in @('2024', '2021', '365')) {
            $path = Join-Path $TestDrive "$id.xml"
            [void](New-StOdtXml -Path $path -ProductId $id -Edition '64')
            [xml]$x = Get-Content -LiteralPath $path -Raw
            $p = Get-StProduct $id
            $x.Configuration.Add.Product.ID | Should -BeExactly $p.OdtId
            $x.Configuration.Add.Channel | Should -BeExactly $p.Channel
            $x.Configuration.Add.OfficeClientEdition | Should -BeExactly '64'
            $x.Configuration.Add.Product.Language.ID | Should -BeExactly 'es-es'
            @($x.Configuration.Property | Where-Object { $_.Name -eq 'AUTOACTIVATE' }).Value | Should -BeExactly '0'
            ($null -ne $x.Configuration.SelectSingleNode('RemoveMSI')) | Should -BeTrue
        }
    }
    It 'Excluye OneDrive solo en Microsoft 365' {
        $path = Join-Path $TestDrive '365b.xml'
        [void](New-StOdtXml -Path $path -ProductId '365')
        [xml]$x = Get-Content -LiteralPath $path -Raw
        @($x.Configuration.Add.Product.ExcludeApp.ID) | Should -Contain 'OneDrive'
    }
    It 'Genera el XML de desinstalación silenciosa' {
        $path = Join-Path $TestDrive 'quitar.xml'
        [void](New-StOdtXml -Path $path -Remove)
        [xml]$x = Get-Content -LiteralPath $path -Raw
        $x.Configuration.Remove.All | Should -BeExactly 'TRUE'
        $x.Configuration.Display.Level | Should -BeExactly 'None'
    }
}

Describe 'Nombres amigables' {
    It 'Traduce los ProductReleaseIds' {
        Get-StFriendlyName 'O365ProPlusRetail' | Should -BeExactly 'Microsoft 365'
        Get-StFriendlyName 'O365HomePremRetail' | Should -BeExactly 'Microsoft 365 Familia o Personal'
        Get-StFriendlyName 'ProPlus2019Retail' | Should -BeExactly 'Office 2019'
        Get-StFriendlyName 'VisioPro2021Retail' | Should -BeExactly 'Visio 2021'
        Get-StFriendlyName 'ProPlusRetail' | Should -BeExactly 'Office (ProPlusRetail)'
    }
    It 'Agrupa dígitos para mostrarlos' {
        Format-StDigitGroups '123456789012' 6 | Should -BeExactly '123456 789012'
    }
}

Describe 'Detección en este equipo' {
    It 'Devuelve un estado aunque no haya Office' {
        $s = Get-StOfficeState
        $s.PSObject.Properties.Name | Should -Contain 'HasAny'
        $s.PSObject.Properties.Name | Should -Contain 'Has365'
    }
}

Describe 'Restos de activadores no oficiales' {
    BeforeEach {
        $pf = Join-Path $TestDrive 'pf'
        $pd = Join-Path $TestDrive 'pd'
        $win = Join-Path $TestDrive 'win'
        foreach ($d in @("$pf\Microsoft Office\root\vfs\System", "$pf\Microsoft Office\root\Office16", $pd, $win)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    }
    AfterEach { Remove-Item -LiteralPath (Join-Path $TestDrive 'pf'), (Join-Path $TestDrive 'pd'), (Join-Path $TestDrive 'win') -Recurse -Force -ErrorAction SilentlyContinue }

    It 'No encuentra nada en un Office limpio' {
        Set-Content -LiteralPath "$pf\Microsoft Office\root\Office16\WINWORD.EXE" -Value 'x'
        @(Get-StActivatorTraces -ProgramFilesDirs @($pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly).Count | Should -Be 0
    }
    It 'Encuentra Ohook dentro de la carpeta de Office' {
        Set-Content -LiteralPath "$pf\Microsoft Office\root\vfs\System\sppc.dll" -Value 'x'
        Set-Content -LiteralPath "$pf\Microsoft Office\root\vfs\System\sppcs.dll" -Value 'x'
        $t = @(Get-StActivatorTraces -ProgramFilesDirs @($pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly)
        $t.Count | Should -Be 2
        @($t | Where-Object { $_.Tool -eq 'Ohook' }).Count | Should -Be 2
        Test-StActivatorAlsoWindows $t | Should -BeFalse
    }
    It 'Encuentra KMSpico, KMSAuto, el KMS en línea y KMS_VL_ALL y avisa por Windows' {
        New-Item -ItemType Directory -Path "$pf\KMSpico", "$pd\KMSAutoS", "$pd\Online_KMS_Activation" -Force | Out-Null
        Set-Content -LiteralPath "$win\SppExtComObjHook.dll" -Value 'x'
        $t = @(Get-StActivatorTraces -ProgramFilesDirs @($pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly)
        $t.Count | Should -Be 4
        Test-StActivatorAlsoWindows $t | Should -BeTrue
    }
    It 'No repite la misma ruta' {
        Set-Content -LiteralPath "$pf\Microsoft Office\root\vfs\System\sppc.dll" -Value 'x'
        @(Get-StActivatorTraces -ProgramFilesDirs @($pf, $pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly).Count | Should -Be 1
    }
    It 'Quita los archivos y carpetas encontrados sin tocar Office' {
        Set-Content -LiteralPath "$pf\Microsoft Office\root\Office16\WINWORD.EXE" -Value 'x'
        Set-Content -LiteralPath "$pf\Microsoft Office\root\vfs\System\sppc.dll" -Value 'x'
        New-Item -ItemType Directory -Path "$pd\KMSAutoS\bin" -Force | Out-Null
        $t = @(Get-StActivatorTraces -ProgramFilesDirs @($pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly)
        Remove-StActivatorTraces $t | Should -Be 2
        Test-Path -LiteralPath "$pf\Microsoft Office\root\vfs\System\sppc.dll" | Should -BeFalse
        Test-Path -LiteralPath "$pd\KMSAutoS" | Should -BeFalse
        Test-Path -LiteralPath "$pf\Microsoft Office\root\Office16\WINWORD.EXE" | Should -BeTrue
        @(Get-StActivatorTraces -ProgramFilesDirs @($pf) -ProgramDataDir $pd -WindowsDir $win -FilesOnly).Count | Should -Be 0
    }
    It 'La revisión completa del equipo no falla' {
        { Get-StActivatorTraces } | Should -Not -Throw
    }
    It 'El patrón de tareas reconoce los activadores y no las tareas de Windows' {
        foreach ($n in @('AutoPico Daily Restart', 'KMSAutoNet', 'Online_KMS_Activation_Script-Renewal', 'Activation-Renewal', 'Activation-Run_Once')) { $n | Should -Match $StActivatorTaskPattern }
        foreach ($n in @('SvcRestartTask', 'SvcRestartTaskLogon', 'Office Automatic Updates 2.0', 'Scheduled Start')) { $n | Should -Not -Match $StActivatorTaskPattern }
    }
}

Describe 'Motor dentro de una tarea en segundo plano (como en la app)' {
    BeforeAll {
        $script:fakeOspp = @'
function Invoke-StOspp {
    param([string[]]$Arguments, [string]$OsppPath)
    if ($Arguments -contains '/dinstid') {
        return "Installation ID for: Office 24, Office24ProPlus2024VL_KMS_Client_AE edition: " + ('1' * 63) + "`nInstallation ID for: Office 24, Office24ProPlus2024VL_MAK_AE edition: " + ('2' * 63)
    }
    return "---------------------------------------`nLICENSE NAME: Office 24, Office24ProPlus2024VL_KMS_Client_AE edition`nLICENSE STATUS:  ---OOB_GRACE---`nLast 5 characters of installed product key: 2YT43`n---------------------------------------`nLICENSE NAME: Office 24, Office24ProPlus2024VL_MAK_AE edition`nLICENSE STATUS:  ---NOTIFICATIONS---`nLast 5 characters of installed product key: KLMNO`n---------------------------------------"
}
'@
        function Invoke-InRunspace([string]$Body) {
            $script = "param(`$sync, `$StConfig)`n" + $StEngine.ToString() + "`n" + $script:fakeOspp + "`n" + $Body
            $ps = [powershell]::Create()
            [void]$ps.AddScript($script).AddArgument($null).AddArgument($StConfig)
            $h = $ps.BeginInvoke()
            $out = $ps.EndInvoke($h)
            $ps.Dispose()
            return , @($out)
        }
    }
    It 'El motor no usa Select-Object -First (detiene la tarea en PowerShell 5.1)' {
        @($StEngine.ToString() -split "`n" | Where-Object { $_ -notmatch '^\s*#' -and $_ -match 'Select-Object\s+-First' }).Count | Should -Be 0
    }
    It 'Get-StMyLicense termina y devuelve la licencia de la clave' {
        $out = Invoke-InRunspace "`$l = Get-StMyLicense -Key 'ABCDE-12345-FGHIJ-67890-KLMNO'; 'nombre=' + `$l.Name; 'fin'"
        $out | Should -Contain 'fin'
        $out | Should -Contain 'nombre=Office 24, Office24ProPlus2024VL_MAK_AE edition'
    }
    It 'Get-StInstallationId termina y elige el ID correcto' {
        $out = Invoke-InRunspace "'iid=' + (Get-StInstallationId -ProductId '2024' -Key 'ABCDE-12345-FGHIJ-67890-KLMNO'); 'fin'"
        $out | Should -Contain 'fin'
        $out | Should -Contain ('iid=' + ('2' * 63))
    }
}

Describe 'Flujo completo de activación en segundo plano (salida real de OSPP)' {
    BeforeAll {
        $fake = @'
function Invoke-StOspp {
    param([string[]]$Arguments, [string]$OsppPath)
    $a = $Arguments -join ' '
    if ($a -match 'dinstid') { $t = "Installation ID for: Office 21, Office21ProPlus2021MSDNR_Retail edition: " + ('2' * 63) }
    elseif ($a -match '/act') { $t = "---Processing---`nERROR CODE: 0xC004C008`n---Exiting---" }
    else { $t = @"
---Processing--------------------------
---------------------------------------
PRODUCT ID: 00502-65321-66671-AA139
SKU ID: 84e442c0-87a0-49b5-bcd1-b161b0b35e4b
LICENSE NAME: Office 24, Office24ProPlus2024VL_MAK_AE2 edition
LICENSE DESCRIPTION: Office 24, RETAIL(MAK) channel
BETA EXPIRATION: 01-01-1601
LICENSE STATUS:  ---OOB_GRACE---
ERROR CODE: 0x4004F00C
ERROR DESCRIPTION: The Software Licensing Service reported that the application is running within the valid grace period.
REMAINING GRACE: 29 days  (43167 minute(s) before expiring)
Last 5 characters of installed product key: 687GD
---------------------------------------
PRODUCT ID: 00469-55029-52251-AA557
SKU ID: 8d77de46-78fb-428d-b8c4-c4a078e8912d
LICENSE NAME: Office 21, Office21ProPlus2021MSDNR_Retail edition
LICENSE DESCRIPTION: Office 21, RETAIL channel
BETA EXPIRATION: 01-01-1601
LICENSE STATUS:  ---NOTIFICATIONS---
ERROR CODE: 0xC004F009
ERROR DESCRIPTION: The Software Licensing Service reported that the grace period expired.
Last 5 characters of installed product key: MP4Y9
---------------------------------------
---------------------------------------
---Exiting-----------------------------
"@ }
    Write-StLog ("OSPP {0}`n{1}" -f (Hide-StSecret $a), (Hide-StSecret $t))
    return $t
}
'@
        $script:fakeReal = $fake
        function Invoke-StAsyncForTest([string]$WorkText, [hashtable]$Params) {
            $log = Join-Path $TestDrive ('proceso-' + [guid]::NewGuid().ToString('N') + '.log')
            $sync = [hashtable]::Synchronized(@{ Steps = [hashtable]::Synchronized(@{}); Detail = ''; LogFile = $log })
            $script = New-StAsyncScript -EngineText ($StEngine.ToString() + "`n" + $script:fakeReal) -WorkText $WorkText
            $pool = [runspacefactory]::CreateRunspacePool(1, 2); $pool.Open()
            $ps = [powershell]::Create(); $ps.RunspacePool = $pool
            [void]$ps.AddScript($script).AddArgument($Params).AddArgument($sync).AddArgument($StConfig)
            $h = $ps.BeginInvoke(); while (-not $h.IsCompleted) { Start-Sleep -Milliseconds 50 }
            $out = @($ps.EndInvoke($h)); $ps.Dispose(); $pool.Close()
            $logText = ''; if (Test-Path -LiteralPath $log) { $logText = Get-Content -LiteralPath $log -Raw }
            return @{ Res = (Get-StAsyncResult -Output $out); Log = $logText }
        }
    }
    It 'La tarea de activación entrega su resultado (antes llegaba vacío: "La tarea terminó sin respuesta")' {
        $r = Invoke-StAsyncForTest 'Invoke-StActivateKey -ProductId $P.ProductId -Key $P.Key' @{ ProductId = '2024'; Key = 'ABCDE-12345-FGHIJ-67890-MP4Y9' }
        ($r.Res -is [hashtable]) | Should -BeTrue
        $r.Res.Ok | Should -BeTrue
        $r.Res.Result.Result | Should -BeExactly 'phone'
        $r.Res.Result.LicenseName | Should -BeExactly 'Office 21, Office21ProPlus2021MSDNR_Retail edition'
        $r.Log | Should -Match 'OSPP /act'
        $r.Log | Should -Not -Match 'ABCDE-12345'
    }
    It 'Obtiene el ID de instalación de la licencia de la clave' {
        $r = Invoke-StAsyncForTest 'Get-StInstallationId -ProductId $P.ProductId -Key $P.Key' @{ ProductId = '2024'; Key = 'ABCDE-12345-FGHIJ-67890-MP4Y9' }
        $r.Res.Ok | Should -BeTrue
        $r.Res.Result | Should -BeExactly ('2' * 63)
    }
    It 'Un error dentro de la tarea llega como mensaje' {
        $r = Invoke-StAsyncForTest 'throw "fallo de prueba"' @{}
        $r.Res.Ok | Should -BeFalse
        $r.Res.Error | Should -Match 'fallo de prueba'
    }
    It 'Una tarea sin salida igual entrega resultado' {
        $r = Invoke-StAsyncForTest '$null = 1' @{}
        $r.Res.Ok | Should -BeTrue
    }
}

Describe 'Lanzador Instalar-Office-SafeTech.cmd (Windows real, solo en CI)' {
    BeforeAll {
        $script:sha = $env:GITHUB_SHA
        function Invoke-StLauncher([string]$CmdPath) {
            $old = @{ Mode = $env:SAFETECH_OFFICE_MODE; Url = $env:SAFETECH_OFFICE_URL }
            try {
                $env:SAFETECH_OFFICE_MODE = 'probe'
                $env:SAFETECH_OFFICE_URL = "https://raw.githubusercontent.com/psgonzalogr/office-setup/$script:sha/office.ps1"
                $out = & cmd.exe /c "`"$CmdPath`" < NUL" 2>&1 | Out-String
                return @{ Out = $out; Code = $LASTEXITCODE }
            } finally {
                $env:SAFETECH_OFFICE_MODE = $old.Mode
                $env:SAFETECH_OFFICE_URL = $old.Url
            }
        }
    }
    It 'El .cmd del repositorio usa saltos de línea de Windows' {
        $bytes = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot '..\Instalar-Office-SafeTech.cmd'))
        $lf = @($bytes | Where-Object { $_ -eq 10 }).Count
        $crlf = ([Text.Encoding]::ASCII.GetString($bytes) -split "`r`n").Count - 1
        $crlf | Should -Be $lf
    }
    It 'El .cmd local descarga y ejecuta el instalador' -Skip:(-not $env:GITHUB_SHA) {
        $r = Invoke-StLauncher (Join-Path $PSScriptRoot '..\Instalar-Office-SafeTech.cmd')
        Write-Host $r.Out
        $r.Out | Should -Match 'SAFETECH-PROBE-OK'
        $r.Code | Should -Be 0
    }
    It 'El .cmd tal como lo entrega GitHub también funciona' -Skip:(-not $env:GITHUB_SHA) {
        $dest = Join-Path $TestDrive 'Instalar-Office-SafeTech.cmd'
        Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/psgonzalogr/office-setup/$script:sha/Instalar-Office-SafeTech.cmd" -OutFile $dest
        $bytes = [IO.File]::ReadAllBytes($dest)
        ([Text.Encoding]::ASCII.GetString($bytes)) | Should -Match "`r`n"
        $r = Invoke-StLauncher $dest
        $r.Out | Should -Match 'SAFETECH-PROBE-OK'
    }
}

Describe 'Pegar datos desde el correo' {
    It 'Encuentra la clave y el código dentro de un texto del correo' {
        $r = Find-StPurchaseData "Hola! Tu clave: abcde-12345-fghij-67890-klmno`nCódigo de activación: st-ab12cd. Saludos"
        $r.Key | Should -BeExactly 'ABCDE-12345-FGHIJ-67890-KLMNO'
        $r.Code | Should -BeExactly 'ST-AB12CD'
    }
    It 'Acepta el código sin guion' {
        (Find-StPurchaseData 'codigo ST AB12CD').Code | Should -BeExactly 'ST-AB12CD'
    }
    It 'No inventa datos si no hay' {
        $r = Find-StPurchaseData 'hola, no tengo nada'
        $r.Key | Should -BeNullOrEmpty
        $r.Code | Should -BeNullOrEmpty
    }
    It 'No confunde una clave más larga' {
        (Find-StPurchaseData 'ABCDE-12345-FGHIJ-67890-KLMNOP').Key | Should -BeNullOrEmpty
    }
}

Describe 'Escala de la ventana' {
    It 'No agranda la letra en pantallas grandes' {
        Get-StScale 1920 1040 | Should -Be 1.0
        Get-StScale 2560 1400 | Should -Be 1.0
    }
    It 'Achica un poco en pantallas chicas, con un mínimo' {
        Get-StScale 1366 728 | Should -BeLessThan 1.0
        Get-StScale 800 500 | Should -Be 0.8
    }
}

Describe 'Ventana maximizada (Windows real, solo en CI)' {
    It 'Al maximizar ocupa el área de trabajo y no tapa la barra de tareas' -Skip:(-not $env:GITHUB_SHA) {
        Add-Type -AssemblyName PresentationFramework
        $xaml = '<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" WindowStyle="None" ResizeMode="CanResize" Width="800" Height="600" ShowInTaskbar="False"><WindowChrome.WindowChrome><WindowChrome CaptionHeight="64" ResizeBorderThickness="7" GlassFrameThickness="0"/></WindowChrome.WindowChrome><Grid/></Window>'
        $w = [Windows.Markup.XamlReader]::Parse($xaml)
        try {
            Enable-StMaximizeFix -Window $w | Should -BeTrue
            $w.Show()
            $w.WindowState = 'Maximized'
            $w.Dispatcher.Invoke([Action] { }, [Windows.Threading.DispatcherPriority]::Background)
            $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper $w).Handle
            $r = New-Object SafeTechMaximizeFix+RECT
            [void][SafeTechMaximizeFix]::GetWindowRect($hwnd, [ref]$r)
            $wa = [SafeTechMaximizeFix]::GetWorkArea($hwnd)
            Write-Host ("Ventana {0},{1},{2},{3} / área de trabajo {4},{5},{6},{7}" -f $r.Left, $r.Top, $r.Right, $r.Bottom, $wa.Left, $wa.Top, $wa.Right, $wa.Bottom)
            $r.Left | Should -Be $wa.Left
            $r.Top | Should -Be $wa.Top
            $r.Right | Should -Be $wa.Right
            $r.Bottom | Should -Be $wa.Bottom
        } finally {
            $w.Close()
        }
    }
}

Describe 'Final de la instalación de Microsoft' {
    It 'Aclara el nombre Microsoft 365 en pocas palabras' {
        $t = Get-StInstallHint -ProductId '2024'
        $t | Should -Match 'ventana de Microsoft'
        $t | Should -Match 'Office 2024'
        $t.Length | Should -BeLessThan 130
        Get-StInstallHint -ProductId '365' | Should -Not -Match 'Aunque diga'
    }
    It 'Lista las ventanas visibles con su programa (también las que no son la principal)' {
        $null = Get-StOdtWindows
        $all = @([SafeTechWindows]::Visible())
        @($all | Where-Object { $_.Pid -gt 0 }).Count | Should -Be $all.Count
        [SafeTechWindows]::ProcessPath($PID) | Should -Match 'powershell'
    }
    It 'No confunde otras ventanas con la de Microsoft' {
        @(Get-StOdtWindows).Count | Should -Be 0
    }
    It 'Cerrar la ventana final no toca otros programas si no hay ventana de Microsoft' {
        $before = @(Get-Process | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero }).Count
        Close-StOdtWindows -WaitSeconds 1 | Should -Be 0
        @(Get-Process | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero }).Count | Should -Be $before
    }
}

Describe 'Desinstalación profunda' {
    It 'Solo apunta a carpetas propias de Office, con ruta completa' {
        $t = Get-StUninstallTargets
        $t.Dirs.Count | Should -BeGreaterThan 3
        foreach ($d in $t.Dirs) {
            [IO.Path]::IsPathRooted($d) | Should -BeTrue
            $d | Should -Match '\\(Microsoft Office|ClickToRun|OFFICE1[56]|OfficeSoftwareProtectionPlatform|Microsoft\\Office)$'
        }
        $t.Dirs | Should -Contain (Join-Path $env:ProgramFiles 'Microsoft Office')
    }
    It 'Nunca toca documentos, correo ni la configuración personal' {
        $t = Get-StUninstallTargets
        $all = @($t.Dirs) + @($t.Keys) + @($t.UserKeys) + @($t.UserDirs)
        foreach ($x in $all) {
            $x | Should -Not -Match '(?i)Documents|Documentos|Desktop|Escritorio|Outlook|\.pst|\.ost|Templates|Signatures|Proof|UProof|\\Word$|\\Excel$|Roaming'
        }
        foreach ($k in $t.UserKeys) { $k | Should -Match '(Licensing|Identity|Registration|ClickToRun)$' }
    }
    It 'Borra una carpeta y sigue si no existe' {
        $d = Join-Path $env:TEMP ("st-prueba-" + [guid]::NewGuid())
        New-Item -ItemType Directory -Path (Join-Path $d 'sub') -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $d 'sub\a.txt') -Value 'x'
        Remove-StPathSafe $d | Should -BeTrue
        Test-Path -LiteralPath $d | Should -BeFalse
        Remove-StPathSafe $d | Should -BeTrue
    }
    It 'Encuentra los perfiles de usuario' {
        $u = @(Get-StUserProfiles)
        $u.Count | Should -BeGreaterThan 0
        foreach ($p in $u) { $p.Sid | Should -Match '^S-1-5-21-' }
    }
    It 'Revisa los restos sin fallar' {
        { Get-StOfficeLeftovers } | Should -Not -Throw
    }
}

Describe 'Informe para soporte' {
    It 'Oculta usuario, equipo, correos, clave y código' {
        $t = 'C:\Users\maria\AppData\Temp\OFICINA-PC-20261124.log cuenta: cliente@ejemplo.cl clave ABCDE-FGHIJ-KLMNO-PQRST-UVW12 codigo ST-AB12CD'
        $r = Protect-StPrivacy $t -UserName 'maria' -ComputerName 'OFICINA-PC'
        $r | Should -Not -Match 'maria'
        $r | Should -Not -Match 'OFICINA-PC'
        $r | Should -Not -Match 'cliente@'
        $r | Should -Match '<usuario>'
        $r | Should -Match '<equipo>'
        $r | Should -Match '<correo>'
        $r | Should -Match 'XXXXX-XXXXX-XXXXX-XXXXX-UVW12'
        $r | Should -Not -Match 'AB12CD'
    }
    It 'Solo reemplaza palabras completas' {
        Protect-StPrivacy 'MiPC PCI PC' -UserName 'zz' -ComputerName 'PC' | Should -Be 'MiPC PCI <equipo>'
    }
}

Describe 'Sesión anterior' {
    It 'Distingue un reinicio del PC de un cierre del instalador' {
        $mark = Get-Date '2026-11-24 10:00'
        Get-StPrevSessionKind -MarkTime $mark -BootTime (Get-Date '2026-11-24 10:05') | Should -Be 'reinicio'
        Get-StPrevSessionKind -MarkTime $mark -BootTime (Get-Date '2026-11-24 08:00') | Should -Be 'cierre'
        Get-StPrevSessionKind -MarkTime $mark -BootTime $null | Should -Be 'cierre'
    }
}

Describe 'Equipo modesto y detalle en vivo' {
    It 'Revisa el equipo sin fallar' {
        $r = Test-StLowEndPc
        $r.Low | Should -BeOfType [bool]
    }
    It 'Anotar un detalle funciona sin la pantalla de avance' {
        { Add-StDetail 'Prueba' } | Should -Not -Throw
    }
}
