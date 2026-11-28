<#
    MaxiTool - by maxitolab
    https://github.com/maxitolab/maxitool

    Herramienta gratuita y de código abierto para optimizar Windows.
    Free and open-source Windows utility.

    Uso / Usage (PowerShell):
        irm https://raw.githubusercontent.com/maxitolab/maxitool/main/maxitool.ps1 | iex

    Licencia MIT. Algunos ajustes están basados en WinUtil de Chris Titus Tech (MIT).
    MIT License. Some tweaks are based on WinUtil by Chris Titus Tech (MIT).

    If you find a bug or think MaxiTool could use an improvement, let us know:
    https://github.com/maxitolab/maxitool/issues
#>

$MT_VERSION = '1.0 BETA'
$MT_URL = 'https://raw.githubusercontent.com/maxitolab/maxitool/main/maxitool.ps1'

# ---------------------------------------------------------------- permisos de administrador
# Igual que WinUtil: si no es administrador (o no es STA, necesario para la ventana),
# se vuelve a abrir en un PowerShell de Windows elevado. Se pide permiso UNA vez.
$mtIsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
$mtIsSta = [Threading.Thread]::CurrentThread.ApartmentState -eq 'STA'
if (-not $mtIsAdmin -or -not $mtIsSta) {
    if ($PSCommandPath) { $mtCmd = "& '$($PSCommandPath.Replace("'", "''"))'" }
    else { $mtCmd = "irm '$MT_URL' | iex" }
    Write-Host 'MaxiTool: pidiendo permisos de administrador... / requesting administrator rights...' -ForegroundColor Cyan
    try {
        Start-Process powershell.exe -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-Command', $mtCmd)
    } catch {
        Write-Host 'MaxiTool necesita permisos de administrador. / MaxiTool needs administrator rights.' -ForegroundColor Red
    }
    return
}

Write-Host 'MaxiTool se está abriendo... / MaxiTool is starting...' -ForegroundColor Cyan

# =====================================================================
#  DATOS (programas, optimizaciones, textos en español e inglés)
# =====================================================================
$MT_PROGRAMS = @(
@{
  'nombre' = 'Google Chrome'
  'categoria' = 'Navegadores'
  'id' = 'Google.Chrome'
},
@{
  'nombre' = 'Mozilla Firefox'
  'categoria' = 'Navegadores'
  'id' = 'Mozilla.Firefox'
},
@{
  'nombre' = 'Brave'
  'categoria' = 'Navegadores'
  'id' = 'Brave.Brave'
},
@{
  'nombre' = 'Thorium'
  'categoria' = 'Navegadores'
  'id' = 'Alex313031.Thorium'
},
@{
  'nombre' = 'Tor Browser'
  'categoria' = 'Navegadores'
  'id' = 'TorProject.TorBrowser'
},
@{
  'nombre' = 'Zen Browser'
  'categoria' = 'Navegadores'
  'id' = 'Zen-Team.Zen-Browser'
},
@{
  'nombre' = 'Ungoogled Chromium'
  'categoria' = 'Navegadores'
  'id' = 'eloston.ungoogled-chromium'
},
@{
  'nombre' = 'Chromium'
  'categoria' = 'Navegadores'
  'id' = 'Hibbiki.Chromium'
},
@{
  'nombre' = 'Helium'
  'categoria' = 'Navegadores'
  'id' = 'ImputNet.Helium'
},
@{
  'nombre' = 'Office 2024 completo'
  'categoria' = 'Oficina'
  'office' = 'ProPlus2024Retail'
},
@{
  'nombre' = 'Excel'
  'categoria' = 'Oficina'
  'office' = 'Excel2024Retail'
},
@{
  'nombre' = 'Word'
  'categoria' = 'Oficina'
  'office' = 'Word2024Retail'
},
@{
  'nombre' = 'PowerPoint'
  'categoria' = 'Oficina'
  'office' = 'PowerPoint2024Retail'
},
@{
  'nombre' = 'VLC'
  'categoria' = 'Multimedia'
  'id' = 'VideoLAN.VLC'
},
@{
  'nombre' = 'OBS Studio'
  'categoria' = 'Multimedia'
  'id' = 'OBSProject.OBSStudio'
},
@{
  'nombre' = 'Discord'
  'categoria' = 'Comunicación'
  'id' = 'Discord.Discord'
},
@{
  'nombre' = 'Telegram'
  'categoria' = 'Comunicación'
  'id' = 'Telegram.TelegramDesktop'
},
@{
  'nombre' = 'Zoom'
  'categoria' = 'Comunicación'
  'id' = 'Zoom.Zoom'
},
@{
  'nombre' = 'Steam'
  'categoria' = 'Juegos'
  'id' = 'Valve.Steam'
},
@{
  'nombre' = 'Epic Games Launcher'
  'categoria' = 'Juegos'
  'id' = 'EpicGames.EpicGamesLauncher'
},
@{
  'nombre' = '7-Zip'
  'categoria' = 'Utilidades'
  'id' = '7zip.7zip'
},
@{
  'nombre' = 'WinRAR'
  'categoria' = 'Utilidades'
  'id' = 'RARLab.WinRAR'
},
@{
  'nombre' = 'Notepad++'
  'categoria' = 'Utilidades'
  'id' = 'Notepad++.Notepad++'
},
@{
  'nombre' = 'Visual Studio Code'
  'categoria' = 'Utilidades'
  'id' = 'Microsoft.VisualStudioCode'
},
@{
  'nombre' = 'CPU-Z'
  'categoria' = 'Utilidades'
  'id' = 'CPUID.CPU-Z'
},
@{
  'nombre' = 'GPU-Z'
  'categoria' = 'Utilidades'
  'id' = 'TechPowerUp.GPU-Z'
},
@{
  'nombre' = 'HWMonitor'
  'categoria' = 'Utilidades'
  'id' = 'CPUID.HWMonitor'
},
@{
  'nombre' = 'Rufus'
  'categoria' = 'Utilidades'
  'id' = 'Rufus.Rufus'
},
@{
  'nombre' = 'qBittorrent'
  'categoria' = 'Utilidades'
  'id' = 'qBittorrent.qBittorrent'
},
@{
  'nombre' = 'Autoruns'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.Sysinternals.Autoruns'
},
@{
  'nombre' = 'DISMTools'
  'categoria' = 'Microsoft Tools'
  'id' = 'CodingWondersSoftware.DISMTools.Stable'
},
@{
  'nombre' = '.NET Desktop Runtime 10'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.DotNet.DesktopRuntime.10'
},
@{
  'nombre' = '.NET Desktop Runtime 6'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.DotNet.DesktopRuntime.6'
},
@{
  'nombre' = '.NET Desktop Runtime 8'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.DotNet.DesktopRuntime.8'
},
@{
  'nombre' = '.NET Desktop Runtime 9'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.DotNet.DesktopRuntime.9'
},
@{
  'nombre' = 'NTLite'
  'categoria' = 'Microsoft Tools'
  'id' = 'Nlitesoft.NTLite'
},
@{
  'nombre' = 'NuGet'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.NuGet'
},
@{
  'nombre' = 'OneDrive'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.OneDrive'
},
@{
  'nombre' = 'PowerShell'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.PowerShell'
},
@{
  'nombre' = 'PowerToys'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.PowerToys'
},
@{
  'nombre' = 'Process Explorer'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.Sysinternals.ProcessExplorer'
},
@{
  'nombre' = 'Process Monitor'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.Sysinternals.ProcessMonitor'
},
@{
  'nombre' = 'RDCMan'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.Sysinternals.RDCMan'
},
@{
  'nombre' = 'TCPView'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.Sysinternals.TCPView'
},
@{
  'nombre' = 'Windows Terminal'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.WindowsTerminal'
},
@{
  'nombre' = 'Visual C++ 2015-2022 32-bit'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.VCRedist.2015+.x86'
},
@{
  'nombre' = 'Visual C++ 2015-2022 64-bit'
  'categoria' = 'Microsoft Tools'
  'id' = 'Microsoft.VCRedist.2015+.x64'
}
)

$MT_OPTIMS = @(
@{
  'nombre' = 'Crear punto de restauración'
  'desc' = 'Hazlo SIEMPRE antes de tocar nada.'
  'tipo' = 'ps'
  'cmd' = 'New-ItemProperty -Path ''HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'' -Name SystemRestorePointCreationFrequency -Value 0 -PropertyType DWord -Force | Out-Null; Enable-ComputerRestore -Drive ''C:\''; Checkpoint-Computer -Description ''MaxiTool'' -RestorePointType MODIFY_SETTINGS; ''Punto de restauración creado.'''
},
@{
  'nombre' = 'Limpiar archivos temporales'
  'desc' = 'Borra %TEMP% y C:\Windows\Temp.'
  'tipo' = 'ps'
  'cmd' = '$a=0; foreach($p in @($env:TEMP,''C:\Windows\Temp'')){ Get-ChildItem $p -Force -ErrorAction SilentlyContinue | ForEach-Object { try { Remove-Item $_.FullName -Recurse -Force -ErrorAction Stop; $a++ } catch {} } }; "Elementos borrados: $a (los que estaban en uso se saltan)"'
},
@{
  'nombre' = 'Vaciar papelera'
  'desc' = 'Vacía la papelera de todas las unidades.'
  'tipo' = 'ps'
  'cmd' = 'Clear-RecycleBin -Force -ErrorAction SilentlyContinue; ''Papelera vaciada.'''
},
@{
  'nombre' = 'Liberador de espacio (Windows)'
  'desc' = 'Abre la herramienta de limpieza de disco.'
  'tipo' = 'cmd'
  'cmd' = 'start cleanmgr'
},
@{
  'nombre' = 'Plan de energía: Máximo rendimiento'
  'desc' = 'Crea y activa el plan ''Máximo rendimiento''.'
  'tipo' = 'ps'
  'cmd' = '$o = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61; if($o -match ''([0-9a-f\-]{36})''){ powercfg -setactive $matches[1]; ''Plan Máximo rendimiento activado.'' } else { powercfg -setactive SCHEME_MIN; ''Plan Alto rendimiento activado.'' }'
},
@{
  'nombre' = 'Efectos visuales: mejor rendimiento'
  'desc' = 'Quita animaciones. Cierra sesión para ver el cambio.'
  'tipo' = 'ps'
  'cmd' = 'Set-ItemProperty -Path ''HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects'' -Name VisualFXSetting -Value 2 -Type DWord -Force; ''Hecho. Cierra sesión para aplicarlo.'''
},
@{
  'nombre' = 'Apps de inicio'
  'desc' = 'Abre la configuración para desactivar apps al arrancar.'
  'tipo' = 'cmd'
  'cmd' = 'start ms-settings:startupapps'
},
@{
  'nombre' = 'Desactivar hibernación'
  'desc' = 'Libera varios GB (borra hiberfil.sys).'
  'tipo' = 'cmd'
  'cmd' = 'powercfg -h off && echo Hibernación desactivada.'
},
@{
  'nombre' = 'Optimizar SSD / disco C:'
  'desc' = 'TRIM en SSD o desfragmentación en HDD. Si es SSD, aplica también tus ajustes de registro.'
  'tipo' = 'ps'
  'cmd' = @'
# ¿C: es SSD o disco duro?
$media = 'Desconocido'
try {
    $num  = (Get-Partition -DriveLetter C -ErrorAction Stop).DiskNumber
    $media = (Get-PhysicalDisk | Where-Object { $_.DeviceId -eq "$num" }).MediaType
} catch {}
"Disco C: $media"
''
'Optimizando la unidad C: ...'
defrag.exe C: /O /U
''
if ($media -eq 'SSD') {
    'Ajustes de registro para SSD (Optimizar SSD.reg):'
    $mm = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
    $pf = "$mm\PrefetchParameters"
    $vals = @(
        @('HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager', 'DisablePagingExecutive', 1),
        @($mm, 'DisablePagingExecutive', 1),
        @($pf, 'EnablePrefetcher', 0),
        @($pf, 'EnableSuperfetch', 0),
        @($pf, 'EnableBoottrace', 0)
    )
    foreach ($v in $vals) {
        try {
            if (-not (Test-Path $v[0])) { New-Item -Path $v[0] -Force | Out-Null }
            Set-ItemProperty -Path $v[0] -Name $v[1] -Value $v[2] -Type DWord -Force -ErrorAction Stop
            "  OK  $($v[1]) = $($v[2])"
        } catch { "  ERROR  $($v[1]) : $($_.Exception.Message)" }
    }
    'Reinicia el PC para aplicar los ajustes.'
} else {
    'No es un SSD: los ajustes de registro para SSD NO se aplican (en disco duro empeorarían el rendimiento).'
}
'@
  'deshacer' = @'
$mm = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
$pf = "$mm\PrefetchParameters"
Set-ItemProperty -Path $mm -Name 'DisablePagingExecutive' -Value 0 -Type DWord -Force
Remove-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name 'DisablePagingExecutive' -ErrorAction SilentlyContinue
Set-ItemProperty -Path $pf -Name 'EnablePrefetcher' -Value 3 -Type DWord -Force
Remove-ItemProperty -Path $pf -Name 'EnableSuperfetch' -ErrorAction SilentlyContinue
Remove-ItemProperty -Path $pf -Name 'EnableBoottrace' -ErrorAction SilentlyContinue
'OK  Valores de Windows por defecto restaurados. Reinicia el PC.'
'@
},
@{
  'nombre' = 'Reparar archivos de sistema (SFC)'
  'desc' = 'Tarda 5-15 min.'
  'tipo' = 'cmd'
  'cmd' = 'sfc /scannow'
},
@{
  'nombre' = 'Reparar imagen de Windows (DISM)'
  'desc' = 'Tarda 10-20 min. Necesita internet.'
  'tipo' = 'cmd'
  'cmd' = 'DISM /Online /Cleanup-Image /RestoreHealth'
},
@{
  'nombre' = 'Reset de red y DNS'
  'desc' = 'Soluciona problemas de conexión. Reinicia después.'
  'tipo' = 'cmd'
  'cmd' = 'ipconfig /flushdns && netsh winsock reset && netsh int ip reset'
},
@{
  'nombre' = 'Buscar actualizaciones de Windows'
  'desc' = 'Abre Windows Update.'
  'tipo' = 'cmd'
  'cmd' = 'start ms-settings:windowsupdate'
},
@{
  'nombre' = 'Quitar recomendaciones de la Store en Inicio'
  'desc' = 'No mostrar apps recomendadas de Microsoft Store al buscar en el menú Inicio.'
  'tipo' = 'ps'
  'cmd' = '$db = "$Env:LocalAppData\Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\LocalState\store.db"; if (Test-Path $db) { icacls $db /deny ''*S-1-1-0:F'' } else { ''No existe store.db en este PC (nada que cambiar).'' }'
  'deshacer' = '$db = "$Env:LocalAppData\Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\LocalState\store.db"; if (Test-Path $db) { icacls $db /remove:d ''*S-1-1-0'' } else { ''No existe store.db en este PC.'' }'
},
@{
  'nombre' = 'Eliminar Telemetría'
  'desc' = 'Reduce los datos que Windows envía a Microsoft (anuncios, diagnóstico, voz, actividad).'
  'tipo' = 'ps'
  'cmd' = @'
function Set-Reg($path, $name, $value) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
'Registro:'
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 0
Set-Reg 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy' 'HasAccepted' 0
Set-Reg 'HKCU:\Software\Microsoft\Input\TIPC' 'Enabled' 0
Set-Reg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitInkCollection' 1
Set-Reg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitTextCollection' 1
Set-Reg 'HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore' 'HarvestContacts' 0
Set-Reg 'HKCU:\Software\Microsoft\Personalization\Settings' 'AcceptedPrivacyPolicy' 0
Set-Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection' 'AllowTelemetry' 0
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_TrackProgs' 0
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 0
Set-Reg 'HKCU:\Software\Microsoft\Siuf\Rules' 'NumberOfSIUFInPeriod' 0
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Siuf\Rules' -Name PeriodInNanoSeconds -ErrorAction SilentlyContinue

''
'Servicios y ajustes:'
try { Set-MpPreference -SubmitSamplesConsent 2 -ErrorAction Stop; '  OK  Defender: no enviar muestras' }
catch { '  AVISO  Defender: no se pudo cambiar (¿otro antivirus o Protección contra alteraciones?)' }
foreach ($s in 'DiagTrack', 'WerSvc') {
    try {
        Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
        Set-Service -Name $s -StartupType Disabled -ErrorAction Stop
        "  OK  Servicio $s desactivado"
    } catch { "  AVISO  Servicio $s : $($_.Exception.Message)" }
}
[Environment]::SetEnvironmentVariable('POWERSHELL_TELEMETRY_OPTOUT', '1', 'Machine')
'  OK  Telemetría de PowerShell 7 desactivada'
''
'Hecho. Reinicia el PC para aplicar todos los cambios.'
'@
},
@{
  'nombre' = 'Quitar Widgets'
  'desc' = 'Elimina los widgets de la barra de tareas (abajo a la izquierda).'
  'tipo' = 'ps'
  'cmd' = @'
# Si el proceso de Widgets sigue abierto, a veces la eliminación falla
Get-Process *Widget* -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
foreach ($pkg in 'Microsoft.WidgetsPlatformRuntime', 'MicrosoftWindows.Client.WebExperience') {
    $found = Get-AppxPackage $pkg -AllUsers -ErrorAction SilentlyContinue
    if (-not $found) { "  --  $pkg no está instalado"; continue }
    try {
        $found | Remove-AppxPackage -AllUsers -ErrorAction Stop
        "  OK  $pkg eliminado"
    } catch { "  ERROR  $pkg : $($_.Exception.Message)" }
}
# Reiniciar el Explorador para que desaparezca de la barra de tareas
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
'Widgets eliminados.'
'@
},
@{
  'nombre' = 'Optimización Rápida'
  'desc' = 'Windows deja de usar tu internet para enviar actualizaciones a otros PCs.'
  'tipo' = 'ps'
  'cmd' = @'
$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization'
try {
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name 'DODownloadMode' -Value 0 -Type DWord -Force -ErrorAction Stop
    'OK  Optimización de distribución desactivada (DODownloadMode = 0).'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Quitar Funciones del Consumidor'
  'desc' = 'Evita que Windows instale apps promocionadas y reduce las sugerencias de la Store.'
  'tipo' = 'ps'
  'cmd' = @'
$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'
try {
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name 'DisableWindowsConsumerFeatures' -Value 1 -Type DWord -Force -ErrorAction Stop
    'OK  Funciones del consumidor desactivadas (DisableWindowsConsumerFeatures = 1).'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Poner servicios en Manual'
  'desc' = 'Ajusta servicios que no hacen falta y agrupa svchost según la RAM (menos procesos).'
  'tipo' = 'ps'
  'cmd' = @'
'Servicios:'
$servicios = [ordered]@{
    'CscService'   = 'Disabled'   # Archivos sin conexión
    'DiagTrack'    = 'Disabled'   # Telemetría
    'MapsBroker'   = 'Manual'     # Mapas descargados
    'StorSvc'      = 'Manual'     # Servicio de almacenamiento
    'SharedAccess' = 'Disabled'   # Conexión compartida a Internet (zona con cobertura móvil)
}
foreach ($s in $servicios.Keys) {
    $tipo = $servicios[$s]
    if (-not (Get-Service -Name $s -ErrorAction SilentlyContinue)) { "  --  $s no existe en este PC"; continue }
    try {
        Set-Service -Name $s -StartupType $tipo -ErrorAction Stop
        "  OK  $s -> $tipo"
    } catch { "  AVISO  $s : $($_.Exception.Message)" }
}
''
'Agrupación de svchost según la RAM:'
try {
    $kb = [int]((Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum / 1KB)
    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control' -Name 'SvcHostSplitThresholdInKB' -Value $kb -Type DWord -Force -ErrorAction Stop
    "  OK  SvcHostSplitThresholdInKB = $kb ($([math]::Round($kb/1MB,1)) GB de RAM)"
} catch { "  ERROR  $($_.Exception.Message)" }
''
'Hecho. Reinicia el PC para aplicar los cambios.'
'@
},
@{
  'nombre' = 'Desactivar Localización'
  'desc' = 'Apaga la ubicación de Windows y la actualización automática de mapas.'
  'tipo' = 'ps'
  'cmd' = @'
function Set-Reg($path, $name, $value, $type) {
    try {
        if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -LiteralPath $path -Name $name -Value $value -Type $type -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
'Servicio:'
if (Get-Service -Name 'lfsvc' -ErrorAction SilentlyContinue) {
    try {
        Stop-Service -Name 'lfsvc' -Force -ErrorAction SilentlyContinue
        Set-Service -Name 'lfsvc' -StartupType Disabled -ErrorAction Stop
        '  OK  lfsvc (Servicio de geolocalización) desactivado'
    } catch { "  AVISO  lfsvc : $($_.Exception.Message)" }
} else { '  --  lfsvc no existe en este PC' }
''
'Registro:'
Set-Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location' 'Value' 'Deny' 'String'
Set-Reg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}' 'SensorPermissionState' 0 'DWord'
Set-Reg 'HKLM:\SYSTEM\Maps' 'AutoUpdateEnabled' 0 'DWord'
''
'Hecho. Reinicia el PC para aplicar los cambios.'
'@
},
@{
  'nombre' = 'Desactivar detección automática de carpetas'
  'desc' = 'El Explorador deja de adivinar el tipo de cada carpeta (navega más rápido). OJO: desactiva la agrupación en el Explorador.'
  'tipo' = 'ps'
  'cmd' = @'
# Carpetas detectadas anteriormente
$bags = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags'
# Tabla de tipos de carpeta
$bagMRU = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU'

# Vaciar la base de datos de vistas del Explorador
Remove-Item -Path $bags -Recurse -Force -ErrorAction SilentlyContinue
"Borrado $bags"
Remove-Item -Path $bagMRU -Recurse -Force -ErrorAction SilentlyContinue
"Borrado $bagMRU"

# Todas las carpetas
$allFolders = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell'
if (!(Test-Path $allFolders)) {
    New-Item -Path $allFolders -Force | Out-Null
    "Creado $allFolders"
}

# Vista genérica
New-ItemProperty -Path $allFolders -Name 'FolderType' -Value 'NotSpecified' -PropertyType String -Force | Out-Null
'FolderType = NotSpecified'

'Cierra sesión y vuelve a entrar, o reinicia el PC, para aplicar los cambios.'
'@
  'deshacer' = @'
$bags = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags'
$bagMRU = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU'
Remove-Item -Path $bags -Recurse -Force -ErrorAction SilentlyContinue
"Borrado $bags"
Remove-Item -Path $bagMRU -Recurse -Force -ErrorAction SilentlyContinue
"Borrado $bagMRU"
'Cierra sesión y vuelve a entrar, o reinicia el PC, para aplicar los cambios.'
'@
},
@{
  'nombre' = 'Finalizar tarea con clic derecho'
  'desc' = 'Añade ''Finalizar tarea'' al clic derecho de la barra de tareas (Windows 11 23H2 o superior).'
  'tipo' = 'ps'
  'cmd' = @'
$p = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings'
try {
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name 'TaskbarEndTask' -Value 1 -Type DWord -Force -ErrorAction Stop
    'OK  "Finalizar tarea" activado. Haz clic derecho en un programa de la barra de tareas.'
    $b = [int](Get-CimInstance Win32_OperatingSystem).BuildNumber
    if ($b -lt 22631) { "AVISO  Este Windows (build $b) es anterior a Windows 11 23H2: puede que no aparezca." }
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
  'deshacer' = @'
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings' -Name 'TaskbarEndTask' -ErrorAction SilentlyContinue
'OK  "Finalizar tarea" desactivado.'
'@
},
@{
  'nombre' = 'Desactivar historial de actividad'
  'desc' = 'Windows deja de guardar y enviar lo que haces (apps, archivos, webs).'
  'tipo' = 'ps'
  'cmd' = @'
$p = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'
if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
foreach ($n in 'EnableActivityFeed', 'PublishUserActivities', 'UploadUserActivities') {
    try {
        Set-ItemProperty -Path $p -Name $n -Value 0 -Type DWord -Force -ErrorAction Stop
        "  OK  $n = 0"
    } catch { "  ERROR  $n : $($_.Exception.Message)" }
}
'@
},
@{
  'nombre' = 'Desactivar WPBT'
  'desc' = 'Impide que la BIOS del fabricante instale programas en Windows sin pedir permiso.'
  'tipo' = 'ps'
  'cmd' = @'
try {
    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name 'DisableWpbtExecution' -Value 1 -Type DWord -Force -ErrorAction Stop
    'OK  WPBT desactivado (DisableWpbtExecution = 1).'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Limpieza de disco automática'
  'desc' = 'Ejecuta la limpieza de disco y limpia componentes de Windows Update. Tarda 5-20 min.'
  'tipo' = 'ps'
  'cmd' = @'
'Limpieza de disco (cleanmgr)...'
Start-Process -FilePath 'cleanmgr.exe' -ArgumentList '/d C: /VERYLOWDISK' -Wait
'  OK  Limpieza de disco terminada'
''
'Limpiando componentes de Windows Update (DISM)...'
Dism.exe /online /Cleanup-Image /StartComponentCleanup /ResetBase
'Hecho.'
'@
},
@{
  'nombre' = 'Deshabilitar Compresión de la RAM'
  'desc' = 'Windows deja de comprimir la memoria (menos uso de CPU). Recomendado con 16 GB de RAM o más.'
  'tipo' = 'ps'
  'cmd' = @'
$gb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
"RAM del equipo: $gb GB"
if ($gb -lt 12) { "AVISO  Con menos de 16 GB de RAM la compresión ayuda: desactivarla puede hacer el PC más lento." }
try {
    Disable-MMAgent -MemoryCompression -ErrorAction Stop
    'OK  Compresión de memoria deshabilitada. Reinicia el PC para aplicarlo.'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
  'deshacer' = @'
try {
    Enable-MMAgent -MemoryCompression -ErrorAction Stop
    'OK  Compresión de memoria habilitada de nuevo. Reinicia el PC.'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Quitar Game Bar'
  'desc' = 'Desinstala la Xbox Game Bar (Win + G) de tu usuario.'
  'tipo' = 'ps'
  'cmd' = @'
$pkg = Get-AppxPackage Microsoft.XboxGamingOverlay
if (-not $pkg) { 'La Game Bar no está instalada en este usuario.'; exit 0 }
try {
    $pkg | Remove-AppxPackage -ErrorAction Stop
    'OK  Game Bar eliminada.'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Quitar Todos los Servicios de Xbox'
  'desc' = 'Desinstala las apps de Xbox de tu usuario (TCUI, Game Overlay, Identity, Speech to Text).'
  'tipo' = 'ps'
  'cmd' = @'
foreach ($n in 'Microsoft.Xbox.TCUI', 'Microsoft.XboxGameOverlay',
               'Microsoft.XboxIdentityProvider', 'Microsoft.XboxSpeechToTextOverlay') {
    $pkg = Get-AppxPackage $n
    if (-not $pkg) { "  --  $n no está instalado"; continue }
    try {
        $pkg | Remove-AppxPackage -ErrorAction Stop
        "  OK  $n eliminado"
    } catch { "  ERROR  $n : $($_.Exception.Message)" }
}
'Hecho.'
'@
},
@{
  'nombre' = 'Desactivar y Eliminar Windows AI'
  'desc' = 'AVANZADO: quita Copilot, la app Microsoft 365 (Office Hub), los componentes de IA y Recall, y desactiva la IA del Bloc de notas. Crea antes un punto de restauración.'
  'tipo' = 'ps'
  'cmd' = @'
'Registro:'
function Set-Reg($path, $name, $value, $type) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
Set-Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' 'SettingsPageVisibility' 'hide:aicomponents' 'String'
Set-Reg 'HKLM:\SOFTWARE\Policies\WindowsNotepad' 'DisableAIFeatures' 1 'DWord'
''
'Paquetes de IA:'
$Appx = (Get-AppxPackage MicrosoftWindows.Client.CoreAI -ErrorAction SilentlyContinue).PackageFullName
if ($Appx) {
    try {
        $Sid = (Get-LocalUser $Env:UserName -ErrorAction Stop).Sid.Value
        New-Item "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore\EndOfLife\$Sid\$Appx" -Force | Out-Null
    } catch { "  AVISO  No se pudo marcar CoreAI como retirado: $($_.Exception.Message)" }
}
foreach ($pat in '*Copilot*', 'Microsoft.MicrosoftOfficeHub') {
    $pk = Get-AppxPackage -AllUsers $pat -ErrorAction SilentlyContinue
    if (-not $pk) { "  --  $pat no está instalado"; continue }
    foreach ($x in $pk) {
        try { $x | Remove-AppxPackage -AllUsers -ErrorAction Stop; "  OK  $($x.Name) eliminado" }
        catch { "  ERROR  $($x.Name) : $($_.Exception.Message)" }
    }
}
if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget uninstall -e --name "Copilot" --silent --force --accept-source-agreements 2>$null | Out-Null
}
if ($Appx) {
    try { Remove-AppxPackage $Appx -ErrorAction Stop; "  OK  CoreAI eliminado" }
    catch { "  ERROR  CoreAI : $($_.Exception.Message)" }
} else { '  --  CoreAI no está instalado' }
''
'Servicios y Recall:'
# WSAIFabricSvc solo existe en algunas versiones de Windows 11
if (Get-Service -Name WSAIFabricSvc -ErrorAction SilentlyContinue) {
    try { Set-Service -Name WSAIFabricSvc -StartupType Disabled -ErrorAction Stop; '  OK  WSAIFabricSvc desactivado' }
    catch { "  AVISO  WSAIFabricSvc : $($_.Exception.Message)" }
} else { '  --  WSAIFabricSvc no existe en este PC' }
if (Get-WindowsOptionalFeature -Online -FeatureName Recall -ErrorAction SilentlyContinue) {
    $RecallCommand = { Disable-WindowsOptionalFeature -FeatureName Recall -Online -NoRestart -ErrorAction Stop | Out-Null }
    $RecallOutput = powershell.exe -NoProfile -NonInteractive -Command $RecallCommand 2>&1
    if ($LASTEXITCODE -ne 0) { "  ERROR  Recall (código $LASTEXITCODE): $(($RecallOutput | Out-String).Trim())" }
    else { '  OK  Recall desactivado' }
} else { '  --  Recall no existe en este PC' }
''
'Windows AI desactivado. Reinicia el PC para aplicar los cambios.'
'@
  'deshacer' = @'
Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'SettingsPageVisibility' -ErrorAction SilentlyContinue
Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\WindowsNotepad' -Name 'DisableAIFeatures' -ErrorAction SilentlyContinue
'  OK  Ajustes de registro restaurados'
if (Get-Service -Name WSAIFabricSvc -ErrorAction SilentlyContinue) {
    Set-Service -Name WSAIFabricSvc -StartupType Manual -ErrorAction SilentlyContinue; '  OK  WSAIFabricSvc en Manual'
}
if (Get-WindowsOptionalFeature -Online -FeatureName Recall -ErrorAction SilentlyContinue) {
    $o = powershell.exe -NoProfile -NonInteractive -Command { Enable-WindowsOptionalFeature -FeatureName Recall -Online -NoRestart -ErrorAction Stop | Out-Null } 2>&1
    if ($LASTEXITCODE -eq 0) { '  OK  Recall activado de nuevo' } else { "  AVISO  Recall: $(($o | Out-String).Trim())" }
}
'Copilot y Microsoft 365 no se reinstalan solos: si los quieres, búscalos en Microsoft Store.'
'Reinicia el PC para aplicar los cambios.'
'@
},
@{
  'nombre' = 'Desactivar indexación de búsqueda'
  'desc' = 'AVANZADO: para el servicio Windows Search (menos uso de disco, útil en discos duros). OJO: buscar archivos en el Explorador y en Inicio será mucho más lento.'
  'tipo' = 'ps'
  'cmd' = @'
$s = Get-Service -Name WSearch -ErrorAction SilentlyContinue
if (-not $s) { '--  El servicio Windows Search (WSearch) no existe en este PC.'; exit 0 }
try {
    Set-Service -Name WSearch -StartupType Disabled -ErrorAction Stop
    '  OK  WSearch -> Deshabilitado'
    if ((Get-Service -Name WSearch).Status -ne 'Stopped') {
        Stop-Service -Name WSearch -Force -ErrorAction Stop
        '  OK  WSearch detenido'
    }
    'Hecho. La indexación de búsqueda está desactivada.'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
  'deshacer' = @'
$s = Get-Service -Name WSearch -ErrorAction SilentlyContinue
if (-not $s) { '--  El servicio Windows Search (WSearch) no existe en este PC.'; exit 0 }
try {
    Set-Service -Name WSearch -StartupType Automatic -ErrorAction Stop
    '  OK  WSearch -> Automático'
    if ((Get-Service -Name WSearch).Status -ne 'Running') {
        Start-Service -Name WSearch -ErrorAction Stop
        '  OK  WSearch iniciado'
    }
    'Hecho. Windows volverá a crear el índice poco a poco.'
} catch { "ERROR  $($_.Exception.Message)"; exit 1 }
'@
},
@{
  'nombre' = 'Desactivar notificaciones y calendario'
  'desc' = 'AVANZADO: quita el centro de notificaciones (incluido el calendario de la barra de tareas) y todos los avisos emergentes. Cierra sesión o reinicia para verlo.'
  'tipo' = 'ps'
  'cmd' = @'
function Set-Reg($path, $name, $value) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
Set-Reg 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableNotificationCenter' 1
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' 'ToastEnabled' 0
'Hecho. Cierra sesión o reinicia el PC para aplicar los cambios.'
'@
  'deshacer' = @'
Remove-ItemProperty -Path 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableNotificationCenter' -ErrorAction SilentlyContinue
'  OK  Centro de notificaciones y calendario restaurados'
try {
    Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' -Name 'ToastEnabled' -Value 1 -Type DWord -Force -ErrorAction Stop
    '  OK  ToastEnabled = 1'
} catch { "  ERROR  ToastEnabled : $($_.Exception.Message)" }
'Hecho. Cierra sesión o reinicia el PC para aplicar los cambios.'
'@
},
@{
  'nombre' = 'Eliminar OneDrive'
  'desc' = 'AVANZADO: desinstala OneDrive sin borrar los archivos del usuario. Si el Escritorio o Documentos están dentro de OneDrive, se para y avisa. Revisa antes que no haya archivos solo en la nube.'
  'tipo' = 'ps'
  'cmd' = @'
$OneDrivePath = $Env:OneDrive
$OneDriveFolderExists = -not [string]::IsNullOrWhiteSpace($OneDrivePath) -and (Test-Path -LiteralPath $OneDrivePath -PathType Container)

# 1) No seguir si el Escritorio, Documentos o Imágenes están dentro de OneDrive
if ($OneDriveFolderExists) {
    $usf = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
    $dentro = @()
    foreach ($k in @{ 'Desktop' = 'Escritorio'; 'Personal' = 'Documentos'; 'My Pictures' = 'Imágenes' }.GetEnumerator()) {
        $v = (Get-ItemProperty -Path $usf -Name $k.Key -ErrorAction SilentlyContinue).($k.Key)
        if ($v -and [Environment]::ExpandEnvironmentVariables($v).StartsWith($OneDrivePath, [StringComparison]::OrdinalIgnoreCase)) {
            $dentro += $k.Value
        }
    }
    if ($dentro) {
        "PARADO  Estas carpetas están dentro de OneDrive: $($dentro -join ', ')."
        '        Si quitas OneDrive ahora, el cliente las verá vacías o en otro sitio.'
        '        Antes: abre OneDrive > Configuración > Sincronización y copia de seguridad >'
        '        Administrar copia de seguridad, y deja de hacer copia de esas carpetas. Luego vuelve a ejecutar esto.'
        exit 1
    }
    $OneDriveAcl = Get-Acl -LiteralPath $OneDrivePath
} else {
    '--  No hay carpeta de OneDrive: no hace falta proteger archivos.'
}

# 2) Buscar el desinstalador (cambia de sitio según la versión de Windows)
$setup = @(
    (Join-Path $Env:SystemRoot 'System32\OneDriveSetup.exe'),
    (Join-Path $Env:SystemRoot 'SysWOW64\OneDriveSetup.exe')
) + @(Get-ChildItem "$Env:LocalAppData\Microsoft\OneDrive\*\OneDriveSetup.exe",
                     "$Env:ProgramFiles\Microsoft OneDrive\*\OneDriveSetup.exe",
                     "${Env:ProgramFiles(x86)}\Microsoft OneDrive\*\OneDriveSetup.exe" -ErrorAction SilentlyContinue |
      Sort-Object LastWriteTime -Descending | ForEach-Object FullName) |
    Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1

try {
    if ($OneDriveFolderExists) {
        # Proteger los archivos del usuario mientras se desinstala
        icacls $OneDrivePath /deny "*S-1-5-32-544:(D,DC)" | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "No se pudo proteger la carpeta de OneDrive (icacls $LASTEXITCODE)." }
        '  OK  Carpeta de OneDrive protegida'
    }
    Get-Process OneDrive -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    'Desinstalando OneDrive...'
    if ($setup) {
        Start-Process -FilePath $setup -ArgumentList '/uninstall' -Wait -ErrorAction Stop
        "  OK  Desinstalador: $setup"
    } elseif (Get-Command winget -ErrorAction SilentlyContinue) {
        winget uninstall --id Microsoft.OneDrive -e --silent --accept-source-agreements
        '  OK  Desinstalado con winget'
    } else {
        throw 'No se encontró el desinstalador de OneDrive ni winget.'
    }

    'Borrando restos de OneDrive...'
    Get-Process FileCoAuth -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    foreach ($r in @("$Env:LocalAppData\Microsoft\OneDrive", "$Env:ProgramData\Microsoft OneDrive")) {
        if (Test-Path -LiteralPath $r) {
            try { Remove-Item -LiteralPath $r -Recurse -Force -ErrorAction Stop; "  OK  Borrado $r" }
            catch { "  AVISO  No se pudo borrar $r : $($_.Exception.Message)" }
        }
    }
} catch {
    "ERROR  $($_.Exception.Message)"
    $fallo = $true
} finally {
    if ($OneDriveFolderExists) {
        # Devolver los permisos aunque algo falle
        Set-Acl -LiteralPath $OneDrivePath -AclObject $OneDriveAcl
        '  OK  Permisos de la carpeta restaurados'
    }
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
}
if ($fallo) { exit 1 }

# Si la carpeta de OneDrive se ha quedado vacía, se quita; si tiene archivos, NO se toca
if ($OneDriveFolderExists -and (Test-Path -LiteralPath $OneDrivePath)) {
    if (-not (Get-ChildItem -LiteralPath $OneDrivePath -Force)) {
        [System.IO.Directory]::Delete($OneDrivePath, $false)
        [Environment]::SetEnvironmentVariable('OneDrive', $null, 'User')
        '  OK  Carpeta vacía de OneDrive quitada'
    } else {
        "  --  Los archivos del usuario siguen en $OneDrivePath (no se han tocado)"
    }
}
if (Test-Path -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Services\OneSyncSvc') {
    try { Set-Service -Name OneSyncSvc -StartupType Disabled -ErrorAction Stop; '  OK  OneSyncSvc desactivado' }
    catch { "  AVISO  OneSyncSvc : $($_.Exception.Message)" }
}
'Hecho. OneDrive eliminado.'
'@
  'deshacer' = @'
'Instalando OneDrive...'
winget install --id Microsoft.OneDrive -e --source winget --silent --accept-package-agreements --accept-source-agreements
if (Test-Path -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Services\OneSyncSvc') {
    Set-Service -Name OneSyncSvc -StartupType Automatic -ErrorAction SilentlyContinue
    '  OK  OneSyncSvc en Automático'
}
'Hecho. Abre OneDrive e inicia sesión para volver a sincronizar.'
'@
},
@{
  'nombre' = 'Eliminar Microsoft Edge'
  'desc' = 'AVANZADO: desinstala Edge del sistema y BORRA su perfil (favoritos, contraseñas). Antes deja otro navegador instalado.'
  'tipo' = 'ps'
  'cmd' = @'
$EdgeAppDir = "${Env:ProgramFiles(x86)}\Microsoft\Edge\Application"
$Path = $null
if (Test-Path -LiteralPath $EdgeAppDir) {
    $Path = Get-ChildItem -Path (Join-Path $EdgeAppDir '*\Installer\setup.exe') -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime | Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $Path) { '--  Microsoft Edge no está instalado.'; exit 0 }
Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
# Archivo vacío en la carpeta del Edge antiguo: así Windows deja usar el desinstalador oficial
New-Item -Path "$Env:SystemRoot\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe\MicrosoftEdge.exe" -ItemType File -Force | Out-Null
"Desinstalando con: $Path"
Start-Process -FilePath $Path -ArgumentList '--uninstall --system-level --force-uninstall --delete-profile' -Wait
if (Test-Path -LiteralPath "$EdgeAppDir\msedge.exe") { 'ERROR  Edge sigue instalado.'; exit 1 }
'  OK  Microsoft Edge eliminado.'
'@
  'deshacer' = @'
'Instalando Microsoft Edge...'
winget install --id Microsoft.Edge -e --source winget --silent --accept-package-agreements --accept-source-agreements
'Hecho.'
'@
}
)

$MT_ADVANCED = @(
'Desactivar indexación de búsqueda',
'Desactivar notificaciones y calendario',
'Desactivar y Eliminar Windows AI',
'Deshabilitar Compresión de la RAM',
'Eliminar Microsoft Edge',
'Eliminar OneDrive',
'Quitar Game Bar',
'Quitar Todos los Servicios de Xbox'
)

$MT_QUICK_OPTIM = @(
'Crear punto de restauración',
'Limpiar archivos temporales',
'Desactivar historial de actividad',
'Quitar Funciones del Consumidor',
'Optimización Rápida',
'Finalizar tarea con clic derecho',
'Desactivar detección automática de carpetas',
'Desactivar Localización',
'Quitar recomendaciones de la Store en Inicio',
'Poner servicios en Manual',
'Eliminar Telemetría',
'Quitar Widgets',
'Desactivar WPBT',
'Limpieza de disco automática'
)

$MT_QUICK_ACCESS = @(
@{
  'nombre' = 'Abrir Administrador de tareas'
  'desc' = 'Ver procesos, rendimiento y apps de inicio.'
  'tipo' = 'cmd'
  'cmd' = 'start taskmgr'
},
@{
  'nombre' = 'Ver programas instalados (winget)'
  'desc' = 'Lista los programas instalados en la consola.'
  'tipo' = 'cmd'
  'cmd' = 'winget list --accept-source-agreements'
},
@{
  'nombre' = 'Reiniciar el PC'
  'desc' = 'Guarda tu trabajo antes. Se cancela con: shutdown /a'
  'tipo' = 'cmd'
  'cmd' = 'shutdown /r /t 10'
  'confirmar' = @'
El PC se reiniciará en 10 segundos.

¿Seguro? Guarda antes lo que tengas abierto.
'@
},
@{
  'nombre' = 'Configuración avanzada del sistema'
  'desc' = 'Rendimiento, memoria virtual, variables de entorno e inicio y recuperación.'
  'tipo' = 'cmd'
  'cmd' = 'start SystemPropertiesAdvanced.exe'
},
@{
  'nombre' = 'Entrar a la BIOS / UEFI'
  'desc' = 'Reinicia el PC directamente en la BIOS. Solo en equipos con UEFI.'
  'tipo' = 'cmd'
  'cmd' = 'shutdown /r /fw /t 5 || echo No se pudo: este PC no tiene UEFI (BIOS antigua). Reinicia y pulsa Supr, F2, F10 o F12 al encender, según la marca.'
  'confirmar' = @'
El PC se reiniciará en 5 segundos y entrará en la BIOS.

¿Seguro? Guarda antes lo que tengas abierto.
'@
}
)

$MT_QUICK_ACCESS_EN = @{
  'Abrir Administrador de tareas' = @{
  'nombre' = 'Open Task Manager'
  'desc' = 'See processes, performance and startup apps.'
}
  'Ver programas instalados (winget)' = @{
  'nombre' = 'List installed programs (winget)'
  'desc' = 'Lists the installed programs in the console.'
}
  'Reiniciar el PC' = @{
  'nombre' = 'Restart the PC'
  'desc' = 'Save your work first. Cancel it with: shutdown /a'
  'confirmar' = @'
The PC will restart in 10 seconds.

Are you sure? Save anything you have open first.
'@
}
  'Configuración avanzada del sistema' = @{
  'nombre' = 'Advanced system settings'
  'desc' = 'Performance, virtual memory, environment variables, and startup and recovery.'
}
  'Entrar a la BIOS / UEFI' = @{
  'nombre' = 'Enter BIOS / UEFI'
  'desc' = 'Restarts the PC straight into the BIOS. Only on UEFI computers.'
  'cmd' = 'shutdown /r /fw /t 5 || echo Could not do it: this PC has no UEFI (legacy BIOS). Restart and press Del, F2, F10 or F12 while it turns on, depending on the brand.'
  'confirmar' = @'
The PC will restart in 5 seconds and enter the BIOS.

Are you sure? Save anything you have open first.
'@
}
}

$MT_OPTIM_EN = @{
  'Crear punto de restauración' = @(
'Create restore point',
'ALWAYS do this before changing anything.'
)
  'Limpiar archivos temporales' = @(
'Clean temporary files',
'Deletes %TEMP% and C:\Windows\Temp.'
)
  'Vaciar papelera' = @(
'Empty Recycle Bin',
'Empties the Recycle Bin on every drive.'
)
  'Liberador de espacio (Windows)' = @(
'Disk Cleanup (Windows)',
'Opens the Windows disk cleanup tool.'
)
  'Plan de energía: Máximo rendimiento' = @(
'Power plan: Ultimate Performance',
'Creates and turns on the ''Ultimate Performance'' power plan.'
)
  'Efectos visuales: mejor rendimiento' = @(
'Visual effects: best performance',
'Removes animations. Sign out to see the change.'
)
  'Apps de inicio' = @(
'Startup apps',
'Opens Settings to turn off apps that start with Windows.'
)
  'Desactivar hibernación' = @(
'Disable hibernation',
'Frees up several GB (deletes hiberfil.sys).'
)
  'Optimizar SSD / disco C:' = @(
'Optimize SSD / drive C:',
'TRIM on SSDs or defragmentation on HDDs. On an SSD it also applies the SSD registry tweaks.'
)
  'Reparar archivos de sistema (SFC)' = @(
'Repair system files (SFC)',
'Takes 5-15 min.'
)
  'Reparar imagen de Windows (DISM)' = @(
'Repair Windows image (DISM)',
'Takes 10-20 min. Needs internet.'
)
  'Reset de red y DNS' = @(
'Reset network and DNS',
'Fixes connection problems. Restart afterwards.'
)
  'Buscar actualizaciones de Windows' = @(
'Check for Windows updates',
'Opens Windows Update.'
)
  'Quitar recomendaciones de la Store en Inicio' = @(
'Remove Store suggestions from Start',
'Stops Microsoft Store apps from being suggested when you search in the Start menu.'
)
  'Eliminar Telemetría' = @(
'Disable telemetry',
'Reduces the data Windows sends to Microsoft (ads, diagnostics, speech, activity).'
)
  'Quitar Widgets' = @(
'Remove Widgets',
'Removes the widgets from the taskbar (bottom left).'
)
  'Optimización Rápida' = @(
'Delivery Optimization off',
'Windows stops using your internet connection to send updates to other PCs.'
)
  'Quitar Funciones del Consumidor' = @(
'Disable consumer features',
'Stops Windows from installing promoted apps and cuts Store suggestions.'
)
  'Poner servicios en Manual' = @(
'Set services to Manual',
'Adjusts services you don''t need and groups svchost by RAM (fewer processes).'
)
  'Desactivar Localización' = @(
'Disable location',
'Turns off Windows location and automatic map updates.'
)
  'Desactivar detección automática de carpetas' = @(
'Disable automatic folder type detection',
'Explorer stops guessing each folder''s type (faster browsing). NOTE: turns off grouping in Explorer.'
)
  'Finalizar tarea con clic derecho' = @(
'End task on right-click',
'Adds ''End task'' to the taskbar right-click menu (Windows 11 23H2 or later).'
)
  'Desactivar historial de actividad' = @(
'Disable activity history',
'Windows stops saving and sending what you do (apps, files, websites).'
)
  'Desactivar WPBT' = @(
'Disable WPBT',
'Stops the manufacturer''s BIOS from installing programs in Windows without asking.'
)
  'Limpieza de disco automática' = @(
'Automatic disk cleanup',
'Runs disk cleanup and cleans up Windows Update components. Takes 5-20 min.'
)
  'Deshabilitar Compresión de la RAM' = @(
'Disable memory compression',
'Windows stops compressing RAM (less CPU use). Recommended with 16 GB of RAM or more.'
)
  'Quitar Game Bar' = @(
'Remove Game Bar',
'Uninstalls the Xbox Game Bar (Win + G) for your user.'
)
  'Quitar Todos los Servicios de Xbox' = @(
'Remove all Xbox services',
'Uninstalls the Xbox apps for your user (TCUI, Game Overlay, Identity, Speech to Text).'
)
  'Desactivar y Eliminar Windows AI' = @(
'Disable and remove Windows AI',
'ADVANCED: removes Copilot, the Microsoft 365 (Office Hub) app, the AI components and Recall, and turns off AI in Notepad. Create a restore point first.'
)
  'Desactivar indexación de búsqueda' = @(
'Disable search indexing',
'ADVANCED: stops the Windows Search service (less disk use, useful on hard drives). NOTE: searching files in Explorer and Start becomes much slower.'
)
  'Desactivar notificaciones y calendario' = @(
'Disable notifications and calendar',
'ADVANCED: removes the notification center (including the taskbar calendar) and all pop-up notifications. Sign out or restart to see it.'
)
  'Eliminar OneDrive' = @(
'Remove OneDrive',
'ADVANCED: uninstalls OneDrive without deleting the user''s files. If Desktop or Documents are inside OneDrive, it stops and warns you. Check first that no files are cloud-only.'
)
  'Eliminar Microsoft Edge' = @(
'Remove Microsoft Edge',
'ADVANCED: uninstalls Edge from the system and DELETES its profile (favorites, passwords). Install another browser first.'
)
}

$MT_CATEGORIES_EN = @{
  'Navegadores' = 'Browsers'
  'Oficina' = 'Office'
  'Multimedia' = 'Multimedia'
  'Comunicación' = 'Communication'
  'Juegos' = 'Games'
  'Utilidades' = 'Utilities'
  'Microsoft Tools' = 'Microsoft Tools'
  'Otros' = 'Other'
}

$MT_TEXTS = @{
  'es' = @{
  'nav_info' = '🖥  Info del PC'
  'info_title' = 'Info del PC'
  'info_sub' = 'Revisa el equipo antes de empezar: hardware, discos, activación y winget.'
  'info_scan' = 'Analizar este PC'
  'info_task' = 'Info del PC'
  'info_msinfo' = 'Información del sistema (msinfo32)'
  'info_battery' = 'Salud de la batería'
  'info_battery_task' = 'Informe de batería'
  'info_battery_file' = 'bateria.html'
  'info_hint' = 'El resultado aparece en la consola de abajo.'
  'lang_button' = '🌐  English'
  'con_clear' = 'Limpiar consola'
  'con_cancel' = 'Cancelar cola'
  'con_stop' = '■ Detener'
  'con_ready' = 'Listo.'
  'con_running' = '⏳ Ejecutando: {title}   ·   en cola: {n}'
  'con_done' = '✔ Terminado: {title}'
  'con_failed' = '✖ {title} terminó con código {rc}'
  'con_stopped' = '■ Tarea detenida por el usuario.'
  'con_stop_error' = 'No se pudo detener: {e}'
  'con_cancelled' = '■ {n} tarea(s) en cola canceladas.'
  'con_not_found' = '✖ No se encontró el programa: {e}'
  'con_error' = '✖ Error: {e}'
  'admin_yes' = '✔ Administrador'
  'admin_no' = '✖ Sin permisos de admin'
  'theme_to_light' = '☀  Modo claro'
  'theme_to_dark' = '🌙  Modo oscuro'
  'dlg_ok' = 'Aceptar'
  'dlg_cancel' = 'Cancelar'
  'need_admin_retry' = '🛡 Esto necesita permisos de administrador: pulsa Sí en el aviso de Windows…'
  'admin_denied' = '✖ No se aceptó el permiso de administrador.'
  'admin_quick_ask' = @'
MaxiTool no tiene permisos de administrador y Windows te pediría permiso {n} veces.

¿Volver a abrir MaxiTool como administrador? (un solo aviso)
'@
  'inst_selected' = 'Instalar seleccionados'
  'inst_all' = 'Marcar todos'
  'inst_none' = 'Desmarcar'
  'inst_search' = 'Buscar en winget…'
  'inst_as_user' = '  · como usuario'
  'inst_task' = 'Instalar {name}'
  'inst_task_user' = 'Instalar {name} (como usuario)'
  'inst_nothing' = 'No has marcado ningún programa.'
  'inst_search_title' = 'Buscar en winget'
  'inst_search_label' = 'Nombre del programa a buscar:'
  'inst_search_task' = 'Buscar ''{term}'''
  'inst_prep_error' = '✖ No se pudo preparar {file}: {e}'
  'inst_missing' = '✖ {file} no va incluido en este MaxiTool (compílalo con instaladores_embebidos.py en la carpeta).'
  'inst_office_msg' = 'Abriendo el instalador oficial de Microsoft... Necesita internet: descarga {name} y se instala solo.'
  'drv_detect' = '🔍 Detectar hardware'
  'drv_hint' = 'Pulsa para ver qué gráfica y fabricante tiene este PC.'
  'drv_detecting' = 'Detectando…'
  'drv_fail' = 'No se pudo detectar el hardware.'
  'drv_open_web' = 'Abrir web'
  'drv_open' = 'Abrir'
  'drv_install' = 'Instalar'
  'drv_check' = 'Revisar'
  'drv_copy' = 'Copiar'
  'drv_nvidia_desc' = 'Drivers oficiales de tarjetas NVIDIA GeForce (web de NVIDIA).'
  'drv_amd_desc' = 'Drivers oficiales de tarjetas y procesadores AMD Radeon/Ryzen.'
  'drv_intel_desc' = 'Busca e instala drivers de Intel (gráficos, wifi, chipset).'
  'drv_intel_task' = 'Instalar Intel Driver & Support Assistant'
  'drv_support' = 'Soporte del fabricante'
  'drv_support_desc' = 'Pulsa «Detectar hardware» para ver el fabricante.'
  'drv_optional' = 'Drivers opcionales (Windows Update)'
  'drv_optional_desc' = 'Drivers que Windows tiene disponibles para este PC.'
  'drv_devmgr' = 'Administrador de dispositivos'
  'drv_devmgr_desc' = 'Ver todos los dispositivos y actualizar drivers a mano.'
  'drv_problems' = 'Dispositivos con problemas'
  'drv_problems_desc' = 'Lista los dispositivos sin driver o con errores.'
  'drv_backup' = 'Copia de seguridad de drivers'
  'drv_backup_desc' = 'Guarda todos los drivers en el Escritorio. Ideal antes de formatear.'
  'drv_support_found' = '{name} (detectado: {fab}).'
  'drv_support_unknown' = 'Fabricante «{fab}» sin página conocida: busca los drivers de su placa base.'
  'drv_status' = 'Gráfica: {gpus}   ·   Equipo: {fab} {model}   ·   Dispositivos con problemas: {prob}'
  'drv_log' = '🎮 Gráfica: {gpus} | Fabricante: {fab} {model} | Dispositivos con problemas: {prob}'
  'drv_log_hint' = '   Los botones resaltados son los que corresponden a este PC.'
  'drv_support_first' = 'Pulsa primero «Detectar hardware». Si el fabricante no es conocido (PC montado por piezas), busca los drivers en la web de la placa base.'
  'nav_update' = '🔄  Windows Update'
  'upd_title' = 'Windows Update'
  'upd_sub' = 'Elige cómo quieres que se actualice Windows. Puedes volver a lo de fábrica cuando quieras.'
  'upd_apply' = 'Aplicar'
  'upd_rec' = 'Recomendado'
  'upd_rec_desc' = 'Seguridad sí, sustos no: las actualizaciones de seguridad llegan con 4 días de margen, las versiones nuevas de Windows se retrasan 1 año, Windows Update no toca tus drivers y no se reinicia solo con la sesión abierta.'
  'upd_def' = 'Predeterminado'
  'upd_def_desc' = 'Lo de fábrica: Windows decide qué, cuándo y cómo actualiza. También deshace los otros dos modos.'
  'upd_off' = 'Desactivar todo'
  'upd_off_desc' = 'AVANZADO: apaga Windows Update por completo (servicios, directivas y tareas). No recibirás parches de seguridad. Solo para casos concretos.'
  'upd_off_confirm' = @'
Vas a desactivar Windows Update por completo.

El PC dejará de recibir parches de seguridad y algunas apps de la Microsoft Store pueden fallar. Para volver atrás, usa «Predeterminado».

¿Seguro?
'@
  'upd_task' = 'Windows Update: {mode}'
  'nav_install' = '📦  Instalar programas'
  'nav_optim' = '⚡  Optimización'
  'nav_custom' = '🚀  Acceso rápido'
  'nav_drivers' = '🎮  Drivers'
  'install_title' = 'Instalar programas'
  'install_sub' = 'Marca los que quieras e instálalos de golpe con winget (instaladores oficiales).'
  'custom_title' = 'Acceso rápido'
  'custom_sub' = 'Atajos útiles con un solo clic.'
  'drivers_title' = 'Drivers'
  'drivers_sub' = 'Detecta la tarjeta gráfica y el fabricante del PC, y te lleva a sus drivers oficiales.'
  'opt_title' = 'Optimización'
  'opt_sub' = 'Herramientas de limpieza, rendimiento y reparación. Empieza por el punto de restauración.'
  'opt_quick' = '⚡ Optimización básica (rápida)'
  'opt_quick_info' = '  = {n} ajustes seguidos (punto de restauración primero)'
  'opt_recommended' = 'Recomendadas'
  'opt_advanced' = 'Avanzadas'
  'opt_run' = 'Ejecutar'
  'opt_undo' = 'Deshacer'
  'opt_undo_task' = 'Deshacer: {name}'
  'opt_quick_confirm' = @'
Se van a ejecutar {n} ajustes seguidos:

{lista}

Puede tardar 10-30 min. ¿Empezar?
'@
  'opt_quick_done_task' = 'Optimización básica completada'
  'opt_quick_done_msg' = 'Todo terminado. Reinicia el PC para aplicar los cambios.'
}
  'en' = @{
  'nav_info' = '🖥  PC Info'
  'info_title' = 'PC Info'
  'info_sub' = 'Check the computer before you start: hardware, disks, activation and winget.'
  'info_scan' = 'Scan this PC'
  'info_task' = 'PC Info'
  'info_msinfo' = 'System Information (msinfo32)'
  'info_battery' = 'Battery health'
  'info_battery_task' = 'Battery report'
  'info_battery_file' = 'battery-report.html'
  'info_hint' = 'The result appears in the console below.'
  'lang_button' = '🌐  Español'
  'con_clear' = 'Clear console'
  'con_cancel' = 'Cancel queue'
  'con_stop' = '■ Stop'
  'con_ready' = 'Ready.'
  'con_running' = '⏳ Running: {title}   ·   queued: {n}'
  'con_done' = '✔ Done: {title}'
  'con_failed' = '✖ {title} finished with code {rc}'
  'con_stopped' = '■ Task stopped by the user.'
  'con_stop_error' = 'Could not stop it: {e}'
  'con_cancelled' = '■ {n} queued task(s) cancelled.'
  'con_not_found' = '✖ Program not found: {e}'
  'con_error' = '✖ Error: {e}'
  'admin_yes' = '✔ Administrator'
  'admin_no' = '✖ No admin rights'
  'theme_to_light' = '☀  Light mode'
  'theme_to_dark' = '🌙  Dark mode'
  'dlg_ok' = 'OK'
  'dlg_cancel' = 'Cancel'
  'need_admin_retry' = '🛡 This needs administrator rights: click Yes in the Windows prompt…'
  'admin_denied' = '✖ Administrator permission was not granted.'
  'admin_quick_ask' = @'
MaxiTool doesn't have administrator rights and Windows would ask for permission {n} times.

Reopen MaxiTool as administrator? (just one prompt)
'@
  'inst_selected' = 'Install selected'
  'inst_all' = 'Select all'
  'inst_none' = 'Clear selection'
  'inst_search' = 'Search winget…'
  'inst_as_user' = '  · as user'
  'inst_task' = 'Install {name}'
  'inst_task_user' = 'Install {name} (as user)'
  'inst_nothing' = 'You haven''t selected any program.'
  'inst_search_title' = 'Search winget'
  'inst_search_label' = 'Name of the program to search for:'
  'inst_search_task' = 'Search ''{term}'''
  'inst_prep_error' = '✖ Could not prepare {file}: {e}'
  'inst_missing' = '✖ {file} is not included in this MaxiTool (build it with instaladores_embebidos.py in the folder).'
  'inst_office_msg' = 'Opening the official Microsoft installer... Needs internet: it downloads {name} and installs it.'
  'drv_detect' = '🔍 Detect hardware'
  'drv_hint' = 'Click to see which graphics card and manufacturer this PC has.'
  'drv_detecting' = 'Detecting…'
  'drv_fail' = 'Could not detect the hardware.'
  'drv_open_web' = 'Open website'
  'drv_open' = 'Open'
  'drv_install' = 'Install'
  'drv_check' = 'Check'
  'drv_copy' = 'Back up'
  'drv_nvidia_desc' = 'Official drivers for NVIDIA GeForce graphics cards (NVIDIA website).'
  'drv_amd_desc' = 'Official drivers for AMD Radeon/Ryzen graphics cards and processors.'
  'drv_intel_desc' = 'Finds and installs Intel drivers (graphics, Wi-Fi, chipset).'
  'drv_intel_task' = 'Install Intel Driver & Support Assistant'
  'drv_support' = 'Manufacturer support'
  'drv_support_desc' = 'Click «Detect hardware» to see the manufacturer.'
  'drv_optional' = 'Optional drivers (Windows Update)'
  'drv_optional_desc' = 'Drivers Windows has available for this PC.'
  'drv_devmgr' = 'Device Manager'
  'drv_devmgr_desc' = 'See every device and update drivers manually.'
  'drv_problems' = 'Devices with problems'
  'drv_problems_desc' = 'Lists devices with missing drivers or errors.'
  'drv_backup' = 'Driver backup'
  'drv_backup_desc' = 'Saves every driver to the Desktop. Ideal before formatting.'
  'drv_support_found' = '{name} (detected: {fab}).'
  'drv_support_unknown' = 'Manufacturer «{fab}» has no known page: look for its motherboard drivers.'
  'drv_status' = 'Graphics: {gpus}   ·   Computer: {fab} {model}   ·   Devices with problems: {prob}'
  'drv_log' = '🎮 Graphics: {gpus} | Manufacturer: {fab} {model} | Devices with problems: {prob}'
  'drv_log_hint' = '   The highlighted buttons are the ones for this PC.'
  'drv_support_first' = 'Click «Detect hardware» first. If the manufacturer isn''t known (custom-built PC), look for the drivers on the motherboard''s website.'
  'nav_update' = '🔄  Windows Update'
  'upd_title' = 'Windows Update'
  'upd_sub' = 'Choose how Windows updates itself. You can go back to the factory settings at any time.'
  'upd_apply' = 'Apply'
  'upd_rec' = 'Recommended'
  'upd_rec_desc' = 'Security yes, surprises no: security updates arrive 4 days after release, new Windows versions are delayed 1 year, Windows Update leaves your drivers alone and doesn''t restart on its own while you''re signed in.'
  'upd_def' = 'Default'
  'upd_def_desc' = 'Factory settings: Windows decides what, when and how it updates. It also undoes the other two modes.'
  'upd_off' = 'Disable everything'
  'upd_off_desc' = 'ADVANCED: turns Windows Update off completely (services, policies and tasks). You won''t get security patches. Only for specific cases.'
  'upd_off_confirm' = @'
You are about to turn Windows Update off completely.

The PC will stop getting security patches and some Microsoft Store apps may fail. To undo it, use «Default».

Are you sure?
'@
  'upd_task' = 'Windows Update: {mode}'
  'nav_install' = '📦  Install apps'
  'nav_optim' = '⚡  Optimization'
  'nav_custom' = '🚀  Quick access'
  'nav_drivers' = '🎮  Drivers'
  'install_title' = 'Install apps'
  'install_sub' = 'Tick the ones you want and install them all at once with winget (official installers).'
  'custom_title' = 'Quick access'
  'custom_sub' = 'Handy shortcuts in a single click.'
  'drivers_title' = 'Drivers'
  'drivers_sub' = 'Detects the graphics card and the PC manufacturer, and takes you to their official drivers.'
  'opt_title' = 'Optimization'
  'opt_sub' = 'Cleanup, performance and repair tools. Start with a restore point.'
  'opt_quick' = '⚡ Basic optimization (quick)'
  'opt_quick_info' = '  = {n} tweaks in a row (restore point first)'
  'opt_recommended' = 'Recommended'
  'opt_advanced' = 'Advanced'
  'opt_run' = 'Run'
  'opt_undo' = 'Undo'
  'opt_undo_task' = 'Undo: {name}'
  'opt_quick_confirm' = @'
{n} tweaks will run in a row:

{lista}

This can take 10-30 min. Start?
'@
  'opt_quick_done_task' = 'Basic optimization finished'
  'opt_quick_done_msg' = 'All done. Restart the PC to apply the changes.'
}
}

$MT_INFO_SCRIPT = @'
$os  = Get-CimInstance Win32_OperatingSystem
$cs  = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = (Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }) -join ', '
$bb  = Get-CimInstance Win32_BaseBoard
$ramTotal = [math]::Round($cs.TotalPhysicalMemory/1GB,1)
$ramLibre = [math]::Round($os.FreePhysicalMemory/1MB,1)
"=== EQUIPO ==="
"Nombre:        $($env:COMPUTERNAME)"
"Fabricante:    $($cs.Manufacturer) $($cs.Model)"
"Placa base:    $($bb.Manufacturer) $($bb.Product)"
""
"=== WINDOWS ==="
"Sistema:       $($os.Caption) ($($os.OSArchitecture))"
"Versión:       $($os.Version)  build $($os.BuildNumber)"
"Encendido desde: $($os.LastBootUpTime)"
""
"=== HARDWARE ==="
"CPU:           $($cpu.Name.Trim())"
"Núcleos:       $($cpu.NumberOfCores) núcleos / $($cpu.NumberOfLogicalProcessors) hilos"
"RAM:           $ramTotal GB (libre: $ramLibre GB)"
"GPU:           $gpu"
""
"=== DISCOS ==="
Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object { "Físico:        $($_.FriendlyName) - $($_.MediaType) - $([math]::Round($_.Size/1GB)) GB - Salud: $($_.HealthStatus)" }
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
  $t=[math]::Round($_.Size/1GB,1); $l=[math]::Round($_.FreeSpace/1GB,1)
  $pct = if($t -gt 0){[math]::Round(100-($l/$t*100))}else{0}
  "Unidad $($_.DeviceID)     $l GB libres de $t GB ($pct% usado)"
}
""
"=== ACTIVACIÓN ==="
$lic = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL AND Name LIKE 'Windows%'" -ErrorAction SilentlyContinue | Select-Object -First 1
if($lic){ $st = switch($lic.LicenseStatus){0{'Sin licencia'}1{'Activado'}2{'Periodo de gracia'}3{'Gracia adicional'}4{'Gracia no genuina'}5{'Notificación'}6{'Gracia extendida'}default{'Desconocido'}}; "Windows:       $st" } else { "Windows:       sin clave instalada" }
""
"=== WINGET ==="
if(Get-Command winget -ErrorAction SilentlyContinue){ "winget:        disponible ($(winget --version))" } else { "winget:        NO disponible -> instala 'Instalador de aplicación' desde Microsoft Store" }
'@

$MT_INFO_SCRIPT_EN = @'
$os  = Get-CimInstance Win32_OperatingSystem
$cs  = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = (Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }) -join ', '
$bb  = Get-CimInstance Win32_BaseBoard
$ramTotal = [math]::Round($cs.TotalPhysicalMemory/1GB,1)
$ramFree  = [math]::Round($os.FreePhysicalMemory/1MB,1)
"=== COMPUTER ==="
"Name:          $($env:COMPUTERNAME)"
"Manufacturer:  $($cs.Manufacturer) $($cs.Model)"
"Motherboard:   $($bb.Manufacturer) $($bb.Product)"
""
"=== WINDOWS ==="
"System:        $($os.Caption) ($($os.OSArchitecture))"
"Version:       $($os.Version)  build $($os.BuildNumber)"
"Running since: $($os.LastBootUpTime)"
""
"=== HARDWARE ==="
"CPU:           $($cpu.Name.Trim())"
"Cores:         $($cpu.NumberOfCores) cores / $($cpu.NumberOfLogicalProcessors) threads"
"RAM:           $ramTotal GB (free: $ramFree GB)"
"GPU:           $gpu"
""
"=== DISKS ==="
Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object { "Physical:      $($_.FriendlyName) - $($_.MediaType) - $([math]::Round($_.Size/1GB)) GB - Health: $($_.HealthStatus)" }
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
  $t=[math]::Round($_.Size/1GB,1); $l=[math]::Round($_.FreeSpace/1GB,1)
  $pct = if($t -gt 0){[math]::Round(100-($l/$t*100))}else{0}
  "Drive $($_.DeviceID)      $l GB free of $t GB ($pct% used)"
}
""
"=== ACTIVATION ==="
$lic = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL AND Name LIKE 'Windows%'" -ErrorAction SilentlyContinue | Select-Object -First 1
if($lic){ $st = switch($lic.LicenseStatus){0{'Unlicensed'}1{'Activated'}2{'Grace period'}3{'Additional grace'}4{'Non-genuine grace'}5{'Notification'}6{'Extended grace'}default{'Unknown'}}; "Windows:       $st" } else { "Windows:       no product key installed" }
""
"=== WINGET ==="
if(Get-Command winget -ErrorAction SilentlyContinue){ "winget:        available ($(winget --version))" } else { "winget:        NOT available -> install 'App Installer' from the Microsoft Store" }
'@

$MT_DRIVER_PROBLEMS_SCRIPT = @'
$d = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.Status -in 'Error', 'Degraded', 'Unknown' }
if (-not $d) { 'OK  No hay dispositivos con problemas de driver.'; exit 0 }
"Dispositivos con problemas: $(@($d).Count)"
$d | ForEach-Object { "  - [$($_.Class)] $($_.FriendlyName)  (estado: $($_.Status))" }
''
'Abre el Administrador de dispositivos para actualizar o instalar sus drivers.'
'@

$MT_DRIVER_PROBLEMS_SCRIPT_EN = @'
$d = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.Status -in 'Error', 'Degraded', 'Unknown' }
if (-not $d) { 'OK  No devices with driver problems.'; exit 0 }
"Devices with problems: $(@($d).Count)"
$d | ForEach-Object { "  - [$($_.Class)] $($_.FriendlyName)  (status: $($_.Status))" }
''
'Open Device Manager to update or install their drivers.'
'@

$MT_DRIVER_BACKUP_SCRIPT = @'
$dest = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Copia drivers " + (Get-Date -Format 'yyyy-MM-dd'))
New-Item -ItemType Directory -Path $dest -Force | Out-Null
"Copiando drivers en: $dest  (tarda unos minutos)..."
$r = Export-WindowsDriver -Online -Destination $dest -ErrorAction Stop
"OK  $(@($r).Count) drivers copiados. Guarda esa carpeta antes de formatear."
'@

$MT_DRIVER_BACKUP_SCRIPT_EN = @'
$dest = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Driver backup " + (Get-Date -Format 'yyyy-MM-dd'))
New-Item -ItemType Directory -Path $dest -Force | Out-Null
"Copying drivers to: $dest  (this takes a few minutes)..."
$r = Export-WindowsDriver -Online -Destination $dest -ErrorAction Stop
"OK  $(@($r).Count) drivers copied. Keep that folder before formatting."
'@

$MT_WU_DEFAULT = @'
function M($es, $en) { if ($EN) { $en } else { $es } }
function Set-Reg($path, $name, $value) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
function Del-Reg($path, $name) {
    if ((Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue) -ne $null) {
        Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
        "  OK  $name"
    }
}
function Set-Svc($name, $startType, $startValue) {
    $svc = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    if (-not (Test-Path $svc)) { "  --  $name"; return }
    try {
        Set-Service -Name $name -StartupType $startType -ErrorAction Stop
        "  OK  $name -> $startType"
    } catch {
        # algunos servicios están protegidos: se intenta por registro
        try {
            Set-ItemProperty -Path $svc -Name Start -Value $startValue -Type DWord -Force -ErrorAction Stop
            "  OK  $name -> $startType"
        } catch { "  " + (M 'AVISO' 'WARNING') + "  $name : $($_.Exception.Message)" }
    }
}
$WUTasks = @('\Microsoft\Windows\WindowsUpdate\', '\Microsoft\Windows\UpdateOrchestrator\')
$AU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
$WU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$DS  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DriverSearching'
$DM  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata'
$UX  = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'

M 'Volviendo a la configuración de fábrica de Windows Update...' 'Restoring the Windows Update factory settings...'
''
M 'Directivas y ajustes:' 'Policies and settings:'
foreach ($k in $WU, $DS) {
    if (Test-Path $k) { Remove-Item -Path $k -Recurse -Force -ErrorAction SilentlyContinue; "  OK  $k" }
}
Del-Reg $DM 'PreventDeviceMetadataFromNetwork'
foreach ($n in 'BranchReadinessLevel', 'DeferFeatureUpdatesPeriodInDays', 'DeferQualityUpdatesPeriodInDays') { Del-Reg $UX $n }
''
M 'Servicios:' 'Services:'
Set-Svc 'wuauserv' 'Manual' 3
Set-Svc 'UsoSvc' 'Automatic' 2
Set-Svc 'WaaSMedicSvc' 'Manual' 3
Set-Svc 'BITS' 'Manual' 3
Start-Service wuauserv -ErrorAction SilentlyContinue
''
M 'Tareas programadas:' 'Scheduled tasks:'
foreach ($tp in $WUTasks) {
    Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | ForEach-Object {
        try { Enable-ScheduledTask -TaskPath $tp -TaskName $_.TaskName -ErrorAction Stop | Out-Null; "  OK  $($_.TaskName)" }
        catch { "  --  $($_.TaskName)" }
    }
}
''
M 'Hecho. Windows Update vuelve a decidirlo todo. Reinicia el PC para aplicarlo.' 'Done. Windows Update decides everything again. Restart the PC to apply it.'
'@

$MT_WU_RECOMMENDED = @'
function M($es, $en) { if ($EN) { $en } else { $es } }
function Set-Reg($path, $name, $value) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
function Del-Reg($path, $name) {
    if ((Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue) -ne $null) {
        Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
        "  OK  $name"
    }
}
function Set-Svc($name, $startType, $startValue) {
    $svc = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    if (-not (Test-Path $svc)) { "  --  $name"; return }
    try {
        Set-Service -Name $name -StartupType $startType -ErrorAction Stop
        "  OK  $name -> $startType"
    } catch {
        # algunos servicios están protegidos: se intenta por registro
        try {
            Set-ItemProperty -Path $svc -Name Start -Value $startValue -Type DWord -Force -ErrorAction Stop
            "  OK  $name -> $startType"
        } catch { "  " + (M 'AVISO' 'WARNING') + "  $name : $($_.Exception.Message)" }
    }
}
$WUTasks = @('\Microsoft\Windows\WindowsUpdate\', '\Microsoft\Windows\UpdateOrchestrator\')
$AU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
$WU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$DS  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DriverSearching'
$DM  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata'
$UX  = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'

M 'Aplicando la configuración recomendada...' 'Applying the recommended settings...'
# por si antes se desactivó todo: volver a encender Windows Update
Del-Reg $AU 'NoAutoUpdate' | Out-Null
Del-Reg $AU 'AUOptions' | Out-Null
foreach ($x in @(@('wuauserv','Manual',3), @('UsoSvc','Automatic',2), @('WaaSMedicSvc','Manual',3))) {
    $cur = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$($x[0])" -Name Start -ErrorAction SilentlyContinue).Start
    if ($cur -eq 4) { Set-Svc $x[0] $x[1] $x[2] }
}
foreach ($tp in $WUTasks) {
    Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | Where-Object State -eq 'Disabled' |
        ForEach-Object { Enable-ScheduledTask -TaskPath $tp -TaskName $_.TaskName -ErrorAction SilentlyContinue | Out-Null }
}
''
M 'Actualizaciones de funciones (versiones nuevas de Windows): se retrasan 365 días' 'Feature updates (new Windows versions): delayed 365 days'
Set-Reg $UX 'BranchReadinessLevel' 20
Set-Reg $UX 'DeferFeatureUpdatesPeriodInDays' 365
''
M 'Actualizaciones de seguridad: se instalan 4 días después de salir' 'Security updates: installed 4 days after release'
Set-Reg $UX 'DeferQualityUpdatesPeriodInDays' 4
''
M 'Drivers: Windows Update deja de cambiarlos por su cuenta' 'Drivers: Windows Update stops replacing them on its own'
Set-Reg $WU 'ExcludeWUDriversInQualityUpdate' 1
Set-Reg $DS 'DontPromptForWindowsUpdate' 1
Set-Reg $DS 'DontSearchWindowsUpdate' 1
Set-Reg $DS 'DriverUpdateWizardWuSearchEnabled' 0
Set-Reg $DM 'PreventDeviceMetadataFromNetwork' 1
''
M 'Reinicios: no se reinicia solo con la sesión abierta' 'Restarts: no automatic restart while you are signed in'
Set-Reg $AU 'NoAutoRebootWithLoggedOnUsers' 1
Set-Reg $AU 'AUPowerManagement' 0
''
M 'Hecho. Seguirás recibiendo las actualizaciones de seguridad. Reinicia el PC para aplicarlo.' 'Done. You will keep getting security updates. Restart the PC to apply it.'
'@

$MT_WU_DISABLE = @'
function M($es, $en) { if ($EN) { $en } else { $es } }
function Set-Reg($path, $name, $value) {
    try {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $name -Value $value -Type DWord -Force -ErrorAction Stop
        "  OK  $name = $value"
    } catch { "  ERROR  $name : $($_.Exception.Message)" }
}
function Del-Reg($path, $name) {
    if ((Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue) -ne $null) {
        Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue
        "  OK  $name"
    }
}
function Set-Svc($name, $startType, $startValue) {
    $svc = "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
    if (-not (Test-Path $svc)) { "  --  $name"; return }
    try {
        Set-Service -Name $name -StartupType $startType -ErrorAction Stop
        "  OK  $name -> $startType"
    } catch {
        # algunos servicios están protegidos: se intenta por registro
        try {
            Set-ItemProperty -Path $svc -Name Start -Value $startValue -Type DWord -Force -ErrorAction Stop
            "  OK  $name -> $startType"
        } catch { "  " + (M 'AVISO' 'WARNING') + "  $name : $($_.Exception.Message)" }
    }
}
$WUTasks = @('\Microsoft\Windows\WindowsUpdate\', '\Microsoft\Windows\UpdateOrchestrator\')
$AU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
$WU  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$DS  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DriverSearching'
$DM  = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata'
$UX  = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'

M 'Desactivando Windows Update por completo...' 'Turning Windows Update off completely...'
''
M 'Directivas:' 'Policies:'
Set-Reg $AU 'NoAutoUpdate' 1
Set-Reg $AU 'AUOptions' 1
''
M 'Servicios:' 'Services:'
Stop-Service -Name wuauserv, UsoSvc, WaaSMedicSvc -Force -ErrorAction SilentlyContinue
Set-Svc 'wuauserv' 'Disabled' 4
Set-Svc 'UsoSvc' 'Disabled' 4
Set-Svc 'WaaSMedicSvc' 'Disabled' 4
''
M 'Tareas programadas:' 'Scheduled tasks:'
foreach ($tp in $WUTasks) {
    Get-ScheduledTask -TaskPath $tp -ErrorAction SilentlyContinue | ForEach-Object {
        try { Disable-ScheduledTask -TaskPath $tp -TaskName $_.TaskName -ErrorAction Stop | Out-Null; "  OK  $($_.TaskName)" }
        catch { "  --  $($_.TaskName) " + (M '(protegida por Windows)' '(protected by Windows)') }
    }
}
''
M 'Hecho. Windows Update está desactivado. Para volver, usa «Predeterminado». Reinicia el PC.' 'Done. Windows Update is off. To undo it, use «Default». Restart the PC.'
'@

$MT_SUPPORT_PAGES = [ordered]@{
  'lenovo' = @(
'Lenovo Vantage / soporte',
'https://pcsupport.lenovo.com/'
)
  'dell' = @(
'Dell SupportAssist / soporte',
'https://www.dell.com/support/home/'
)
  'hp' = @(
'HP Support Assistant / soporte',
'https://support.hp.com/drivers'
)
  'hewlett' = @(
'HP Support Assistant / soporte',
'https://support.hp.com/drivers'
)
  'asus' = @(
'ASUS - centro de descargas',
'https://www.asus.com/support/download-center/'
)
  'acer' = @(
'Acer - drivers y manuales',
'https://www.acer.com/support'
)
  'msi' = @(
'MSI - soporte',
'https://www.msi.com/support/download'
)
  'gigabyte' = @(
'Gigabyte - soporte',
'https://www.gigabyte.com/Support'
)
  'samsung' = @(
'Samsung - soporte',
'https://www.samsung.com/support/'
)
  'toshiba' = @(
'Dynabook / Toshiba - soporte',
'https://support.dynabook.com/'
)
  'microsoft' = @(
'Surface - drivers',
'https://support.microsoft.com/surface'
)
}

$MT_NVIDIA_URL = 'https://www.nvidia.com/es-es/software/nvidia-app/'

$MT_AMD_URL = 'https://www.amd.com/es/support/download/drivers.html'

# =====================================================================
#  MOTOR (tareas en segundo plano, ventana, páginas)
# =====================================================================

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Si algo falla al abrir, se muestra el error en vez de cerrarse sin avisar
trap {
    $msg = "MaxiTool no se pudo abrir / could not start:`n`n$($_.Exception.Message)`n`n$($_.InvocationInfo.PositionMessage)"
    try { [void][System.Windows.MessageBox]::Show($msg, 'MaxiTool', 'OK', 'Error') } catch { Write-Host $msg -ForegroundColor Red }
    break
}

Add-Type -Namespace MaxiTool -Name Native -MemberDefinition @'
[DllImport("dwmapi.dll")]
public static extern int DwmSetWindowAttribute(System.IntPtr hwnd, int attr, ref int value, int size);
'@ -ErrorAction SilentlyContinue

# ---------------------------------------------------------------- estado
$script:Lang  = 'es'
$script:Theme = 'oscuro'
$script:CurrentPage = 'info'
$script:Checked = New-Object 'System.Collections.Generic.HashSet[string]'
$script:DrvData = $null

$THEMES = @{
    oscuro = @{
        bg = '#0f1020'; panel = '#181a2e'; sidebar = '#131427'; card = '#20233d'; border = '#20233d'
        soft = '#2c3052'; soft_hi = '#3a3f6b'; text = '#e5e7eb'; muted = '#9ca3af'
        accent = '#4f46e5'; accent_hi = '#6366f1'; cat = '#818cf8'; nav_hover = '#20233d'
        green = '#22c55e'; red = '#ef4444'; danger_bg = '#3b1d25'; danger_fg = '#fca5a5'; danger_hi = '#5b2530'
        console_bg = '#0a0b16'; console_fg = '#cbd5e1'; console_title = '#a5b4fc'; console_ok = '#22c55e'; console_err = '#f87171'
    }
    claro = @{
        bg = '#f3f4f7'; panel = '#f3f4f7'; sidebar = '#e9ebf0'; card = '#ffffff'; border = '#dfe2e8'
        soft = '#e8eaf0'; soft_hi = '#dcdfe7'; text = '#1b1c22'; muted = '#5f6470'
        accent = '#4f46e5'; accent_hi = '#4338ca'; cat = '#4f46e5'; nav_hover = '#dde0e8'
        green = '#15803d'; red = '#c62828'; danger_bg = '#fdecec'; danger_fg = '#b42318'; danger_hi = '#fadcdc'
        console_bg = '#ffffff'; console_fg = '#2b2f3a'; console_title = '#4338ca'; console_ok = '#15803d'; console_err = '#c62828'
    }
}

function T([string]$key) { $MT_TEXTS[$script:Lang][$key] }
function F([string]$text, [hashtable]$vals) {
    foreach ($k in $vals.Keys) { $text = $text.Replace('{' + $k + '}', [string]$vals[$k]) }
    $text
}
function Brush([string]$hex) {
    $b = New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.ColorConverter]::ConvertFromString($hex))
    $b.Freeze(); $b
}
function Get-OptimText($o) {
    if ($script:Lang -eq 'en' -and $MT_OPTIM_EN.ContainsKey($o.nombre)) { return $MT_OPTIM_EN[$o.nombre] }
    return @($o.nombre, $o.desc)
}

# ---------------------------------------------------------------- tareas en segundo plano
# Una cola: las tareas se ejecutan de una en una y su salida va a la consola.
$script:Sync = [hashtable]::Synchronized(@{
    Queue   = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
    Out     = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
    Proc    = $null
    Running = $null
})

$workerScript = {
    param($Sync)
    while ($true) {
        $task = $null
        if (-not $Sync.Queue.TryDequeue([ref]$task)) { Start-Sleep -Milliseconds 120; continue }
        $Sync.Running = $task.Title
        $Sync.Out.Enqueue(@('status', $null))
        $Sync.Out.Enqueue(@('title', "`n▶ $($task.Title)"))
        try {
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            if ($task.Kind -eq 'ps') {
                $full = "[Console]::OutputEncoding=[System.Text.Encoding]::UTF8`n`$ProgressPreference='SilentlyContinue'`n" +
                        "& {`n" + $task.Cmd + "`n} *>&1 | ForEach-Object { `"`$_`" }"
                $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($full))
                $psi.FileName = 'powershell.exe'
                $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -EncodedCommand $enc"
            } else {
                $psi.FileName = 'cmd.exe'
                $psi.Arguments = '/d /s /c "chcp 65001>nul & ' + $task.Cmd + '"'
            }
            $psi.UseShellExecute = $false
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $psi.CreateNoWindow = $true
            $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
            $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
            $p = [System.Diagnostics.Process]::Start($psi)
            $Sync.Proc = $p
            $errTask = $p.StandardError.ReadToEndAsync()
            while ($null -ne ($line = $p.StandardOutput.ReadLine())) {
                $line = $line.Replace([string][char]0, '')   # sfc escribe en UTF-16
                # winget dibuja su barra de progreso y su ruedita (- \ | /): esas líneas se saltan
                if ($line -match '^[\s\-\\|/█▒░]*$' -or $line -match '^\s*[█▒░]+\s') { continue }
                $Sync.Out.Enqueue(@('line', $line))
            }
            $p.WaitForExit()
            foreach ($l in ($errTask.Result -split "`r?`n")) {
                if ($l.Trim()) { $Sync.Out.Enqueue(@('err', $l.Replace([string][char]0, ''))) }
            }
            if ($p.ExitCode -eq 0) { $Sync.Out.Enqueue(@('ok', $task.DoneText)) }
            else { $Sync.Out.Enqueue(@('err', $task.FailText.Replace('{rc}', [string]$p.ExitCode))) }
        } catch {
            $Sync.Out.Enqueue(@('err', "✖ Error: $($_.Exception.Message)"))
        } finally {
            $Sync.Proc = $null
            $Sync.Running = $null
            $Sync.Out.Enqueue(@('status', $null))
        }
    }
}

$script:WorkerRs = [runspacefactory]::CreateRunspace()
$script:WorkerRs.Open()
$script:WorkerPs = [powershell]::Create()
$script:WorkerPs.Runspace = $script:WorkerRs
[void]$script:WorkerPs.AddScript($workerScript).AddArgument($script:Sync)
[void]$script:WorkerPs.BeginInvoke()

function Add-Task([string]$title, [string]$kind, [string]$cmd) {
    $task = @{
        Title    = $title; Kind = $kind; Cmd = $cmd
        DoneText = (F (T 'con_done') @{ title = $title })
        FailText = (F (T 'con_failed') @{ title = $title; rc = '{rc}' })
    }
    $script:Sync.Queue.Enqueue($task)
    $script:Sync.Out.Enqueue(@('status', $null))
}

function Stop-CurrentTask {
    $p = $script:Sync.Proc
    if ($p -and -not $p.HasExited) {
        try {
            Start-Process taskkill.exe -ArgumentList "/F /T /PID $($p.Id)" -WindowStyle Hidden -Wait
            Write-Console 'err' (T 'con_stopped')
        } catch { Write-Console 'err' (F (T 'con_stop_error') @{ e = $_.Exception.Message }) }
    }
}

function Clear-TaskQueue {
    $n = 0; $x = $null
    while ($script:Sync.Queue.TryDequeue([ref]$x)) { $n++ }
    if ($n) { Write-Console 'err' (F (T 'con_cancelled') @{ n = $n }) }
    Update-Status
}

# Trabajo corto en segundo plano que devuelve un resultado (ej. detectar hardware)
function Start-Bg([scriptblock]$work, [scriptblock]$done) {
    $ps = [powershell]::Create().AddScript($work)
    $handle = $ps.BeginInvoke()
    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(150)
    $timer.Tag = @{ Ps = $ps; Handle = $handle; Done = $done }
    $timer.Add_Tick({
        $st = $this.Tag
        if ($st.Handle.IsCompleted) {
            $this.Stop()
            $res = $null
            try { $res = $st.Ps.EndInvoke($st.Handle) } catch {}
            $st.Ps.Dispose()
            & $st.Done $res
        }
    })
    $timer.Start()
}

# ---------------------------------------------------------------- estilos (XAML)
$stylesXaml = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <Style x:Key="BaseBtn" TargetType="Button">
    <Setter Property="FontFamily" Value="Segoe UI"/>
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="Padding" Value="14,7"/>
    <Setter Property="BorderThickness" Value="0"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="0" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
              <Setter TargetName="b" Property="Background" Value="{Binding Tag, RelativeSource={RelativeSource TemplatedParent}}"/>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Accent" TargetType="Button" BasedOn="{StaticResource BaseBtn}">
    <Setter Property="Background" Value="{DynamicResource accent}"/>
    <Setter Property="Tag" Value="{DynamicResource accent_hi}"/>
    <Setter Property="Foreground" Value="White"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="HorizontalContentAlignment" Value="Center"/>
  </Style>
  <Style x:Key="Ghost" TargetType="Button" BasedOn="{StaticResource BaseBtn}">
    <Setter Property="Background" Value="{DynamicResource soft}"/>
    <Setter Property="Tag" Value="{DynamicResource soft_hi}"/>
    <Setter Property="Foreground" Value="{DynamicResource text}"/>
    <Setter Property="HorizontalContentAlignment" Value="Center"/>
  </Style>
  <Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource BaseBtn}">
    <Setter Property="Background" Value="{DynamicResource danger_bg}"/>
    <Setter Property="Tag" Value="{DynamicResource danger_hi}"/>
    <Setter Property="Foreground" Value="{DynamicResource danger_fg}"/>
    <Setter Property="HorizontalContentAlignment" Value="Center"/>
  </Style>
  <Style x:Key="Nav" TargetType="Button" BasedOn="{StaticResource BaseBtn}">
    <Setter Property="Background" Value="{DynamicResource sidebar}"/>
    <Setter Property="Tag" Value="{DynamicResource nav_hover}"/>
    <Setter Property="Foreground" Value="{DynamicResource muted}"/>
    <Setter Property="FontSize" Value="14"/>
    <Setter Property="Padding" Value="16,10"/>
    <Setter Property="Margin" Value="10,2"/>
    <Setter Property="HorizontalContentAlignment" Value="Left"/>
  </Style>
  <Style x:Key="NavOn" TargetType="Button" BasedOn="{StaticResource Nav}">
    <Setter Property="Background" Value="{DynamicResource accent}"/>
    <Setter Property="Tag" Value="{DynamicResource accent_hi}"/>
    <Setter Property="Foreground" Value="White"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
  </Style>
  <Style x:Key="Side" TargetType="Button" BasedOn="{StaticResource Nav}">
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="Padding" Value="16,7"/>
  </Style>
  <Style TargetType="CheckBox">
    <Setter Property="Foreground" Value="{DynamicResource text}"/>
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="VerticalContentAlignment" Value="Center"/>
  </Style>
  <Style TargetType="TextBox">
    <Setter Property="Background" Value="{DynamicResource card}"/>
    <Setter Property="Foreground" Value="{DynamicResource text}"/>
    <Setter Property="BorderBrush" Value="{DynamicResource border}"/>
    <Setter Property="CaretBrush" Value="{DynamicResource text}"/>
    <Setter Property="Padding" Value="6"/>
  </Style>
</ResourceDictionary>
'@

# ---------------------------------------------------------------- ventana
$win = New-Object System.Windows.Window
$win.Title = "MaxiTool $MT_VERSION"
$win.Width = 1180; $win.Height = 780
$win.MinWidth = 960; $win.MinHeight = 620
$win.WindowStartupLocation = 'CenterScreen'
$win.FontFamily = 'Segoe UI'
$win.Resources.MergedDictionaries.Add([Windows.Markup.XamlReader]::Parse($stylesXaml))

function Set-Theme([string]$name) {
    $script:Theme = $name
    # .BaseObject: WPF necesita el pincel tal cual, no envuelto por PowerShell
    foreach ($k in $THEMES[$name].Keys) { $win.Resources[$k] = (Brush $THEMES[$name][$k]).psobject.BaseObject }
    Set-TitleBar
}
function Set-TitleBar {
    try {
        $h = (New-Object System.Windows.Interop.WindowInteropHelper $win).Handle
        if ($h -eq [IntPtr]::Zero) { return }
        $v = [int]($script:Theme -eq 'oscuro')
        if ([MaxiTool.Native]::DwmSetWindowAttribute($h, 20, [ref]$v, 4) -ne 0) {
            [void][MaxiTool.Native]::DwmSetWindowAttribute($h, 19, [ref]$v, 4)
        }
    } catch {}
}
Set-Theme 'oscuro'
$win.Add_SourceInitialized({ Set-TitleBar })

function New-ColDef($width) { $c = New-Object System.Windows.Controls.ColumnDefinition; $c.Width = $width; $c }
function New-RowDef($height, [double]$min) { $r = New-Object System.Windows.Controls.RowDefinition; $r.Height = $height; $r.MinHeight = $min; $r }
function Dyn($el, $prop, [string]$key) { $el.SetResourceReference($prop, $key); $el }
function New-Text([string]$text, [double]$size = 13, [string]$color = 'text', [string]$weight = 'Normal') {
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = $text; $t.FontSize = $size; $t.FontWeight = $weight; $t.TextWrapping = 'Wrap'
    Dyn $t ([System.Windows.Controls.TextBlock]::ForegroundProperty) $color
}
function New-Btn([string]$text, [string]$style, $tag, [scriptblock]$onClick) {
    $b = New-Object System.Windows.Controls.Button
    $b.Content = $text
    $b.Style = $win.Resources[$style]
    if ($null -ne $tag) { $b.DataContext = $tag }
    $b.Add_Click($onClick)
    $b
}
function New-Card {
    $c = New-Object System.Windows.Controls.Border
    $c.CornerRadius = 0; $c.BorderThickness = 1; $c.Padding = '12,10'; $c.Margin = '4'
    Dyn $c ([System.Windows.Controls.Border]::BackgroundProperty) 'card' | Out-Null
    Dyn $c ([System.Windows.Controls.Border]::BorderBrushProperty) 'border'
}
# Tarjeta: título + descripción a la izquierda, botones a la derecha
function New-InfoCard([string]$title, [string]$desc, [object[]]$buttons) {
    $c = New-Card
    $g = New-Object System.Windows.Controls.Grid
    $g.ColumnDefinitions.Add((New-ColDef ([System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star))))
    $g.ColumnDefinitions.Add((New-ColDef ([System.Windows.GridLength]::Auto)))
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.VerticalAlignment = 'Center'
    [void]$sp.Children.Add((New-Text $title 13.5 'text' 'SemiBold'))
    if ($desc) { [void]$sp.Children.Add((New-Text $desc 12 'muted')) }
    [void]$g.Children.Add($sp)
    $bp = New-Object System.Windows.Controls.StackPanel
    $bp.VerticalAlignment = 'Center'; $bp.Margin = '10,0,0,0'
    foreach ($b in $buttons) { $b.MinWidth = 90; $b.Margin = '0,2'; [void]$bp.Children.Add($b) }
    [System.Windows.Controls.Grid]::SetColumn($bp, 1)
    [void]$g.Children.Add($bp)
    $c.Child = $g
    $c
}
function New-Grid([int]$cols) {
    $u = New-Object System.Windows.Controls.Primitives.UniformGrid
    $u.Columns = $cols
    $u
}
function New-Page([string]$title, [string]$sub) {
    $sp = New-Object System.Windows.Controls.StackPanel
    $sp.Margin = '24,18,24,10'
    [void]$sp.Children.Add((New-Text $title 24 'text' 'SemiBold'))
    $s = New-Text $sub 13 'muted'; $s.Margin = '0,2,0,12'
    [void]$sp.Children.Add($s)
    $sp
}
function New-Scroll($inner) {
    $sv = New-Object System.Windows.Controls.ScrollViewer
    $sv.VerticalScrollBarVisibility = 'Auto'
    $sv.Content = $inner.psobject.BaseObject
    $sv
}
function New-Cat([string]$text) {
    $t = New-Text $text 14 'cat' 'SemiBold'
    $t.Margin = '4,12,0,4'
    $t
}

# ---------------------------------------------------------------- consola
$console = New-Object System.Windows.Controls.RichTextBox
$console.IsReadOnly = $true
$console.BorderThickness = 0
$console.FontFamily = 'Consolas'; $console.FontSize = 12.5
$console.VerticalScrollBarVisibility = 'Auto'
$console.Padding = '8'
Dyn $console ([System.Windows.Controls.Control]::BackgroundProperty) 'console_bg' | Out-Null
Dyn $console ([System.Windows.Controls.Control]::ForegroundProperty) 'console_fg' | Out-Null
$console.Document.PagePadding = '0'
$script:ConPara = New-Object System.Windows.Documents.Paragraph
$script:ConPara.Margin = '0'
$console.Document.Blocks.Add($script:ConPara)

function Write-Console([string]$kind, [string]$text) {
    $run = New-Object System.Windows.Documents.Run ($text + "`n")
    switch ($kind) {
        'title' { $run.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, 'console_title'); $run.FontWeight = 'Bold' }
        'ok'    { $run.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, 'console_ok') }
        'err'   { $run.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, 'console_err') }
    }
    $script:ConPara.Inlines.Add($run)
    $console.ScrollToEnd()
}

$statusText = New-Text '' 12 'muted'
$statusText.VerticalAlignment = 'Center'
function Update-Status {
    $n = $script:Sync.Queue.Count + [int][bool]$script:Sync.Running
    if ($script:Sync.Running) {
        $statusText.Text = F (T 'con_running') @{ title = $script:Sync.Running; n = [Math]::Max($n - 1, 0) }
    } elseif ($n -le 0) { $statusText.Text = T 'con_ready' }
}

$poll = New-Object System.Windows.Threading.DispatcherTimer
$poll.Interval = [TimeSpan]::FromMilliseconds(80)
$poll.Add_Tick({
    $item = $null
    $count = 0
    while ($count -lt 200 -and $script:Sync.Out.TryDequeue([ref]$item)) {
        $count++
        if ($item[0] -eq 'status') { Update-Status }
        else { Write-Console $item[0] $item[1] }
    }
})
$poll.Start()

# ---------------------------------------------------------------- acciones
function Invoke-Optim($o, [bool]$undo) {
    $name = (Get-OptimText $o)[0]
    $title = if ($undo) { F (T 'opt_undo_task') @{ name = $name } } else { $name }
    $cmd = if ($undo) { $o.deshacer } else { $o.cmd }
    Add-Task $title $o.tipo $cmd
}

function Invoke-QuickOptim {
    $tareas = @(foreach ($n in $MT_QUICK_OPTIM) { $MT_OPTIMS | Where-Object { $_.nombre -eq $n } | Select-Object -First 1 })
    $i = 0
    $lista = ($tareas | ForEach-Object { $i++; "  $i. $((Get-OptimText $_)[0])" }) -join "`n"
    $msg = F (T 'opt_quick_confirm') @{ n = $tareas.Count; lista = $lista }
    if ([System.Windows.MessageBox]::Show($win, $msg, 'MaxiTool', 'YesNo', 'Question') -ne 'Yes') { return }
    foreach ($o in $tareas) { Invoke-Optim $o $false }
    Add-Task (T 'opt_quick_done_task') 'ps' ("'" + (T 'opt_quick_done_msg').Replace("'", "''") + "'")
}

function Get-OfficeScript($p) {
    $lang = (Get-UICulture).Name.ToLower()
    if (-not $lang) { $lang = 'en-us' }
    $msg = F (T 'inst_office_msg') @{ name = $p.nombre }
    $en = if ($script:Lang -eq 'en') { '$true' } else { '$false' }
@"
`$EN = $en
`$url = 'https://c2rsetup.officeapps.live.com/c2r/download.aspx?ProductreleaseID=$($p.office)&platform=x64&language=$lang&version=O16GA'
`$file = Join-Path `$env:TEMP 'MaxiTool_$($p.office).exe'
'$($msg.Replace("'", "''"))'
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri `$url -OutFile `$file -UseBasicParsing
    `$sig = Get-AuthenticodeSignature `$file
    if (`$sig.Status -ne 'Valid' -or `$sig.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
        if (`$EN) { 'ERROR  The installer is not signed by Microsoft: it will not be run.' } else { 'ERROR  El instalador no está firmado por Microsoft: no se abre.' }
        exit 1
    }
    if (`$EN) { 'OK  Official installer signed by Microsoft.' } else { 'OK  Instalador oficial firmado por Microsoft.' }
    Start-Process -FilePath `$file -Wait
} catch { "ERROR  `$(`$_.Exception.Message)"; exit 1 }
finally { Remove-Item `$file -Force -ErrorAction SilentlyContinue }
"@
}

function Install-Selected {
    $sel = @($MT_PROGRAMS | Where-Object { $script:Checked.Contains((Get-ProgKey $_)) })
    if (-not $sel) { [void][System.Windows.MessageBox]::Show($win, (T 'inst_nothing'), 'MaxiTool'); return }
    foreach ($p in $sel) {
        $title = F (T 'inst_task') @{ name = $p.nombre }
        if ($p.office) { Add-Task $title 'ps' (Get-OfficeScript $p) }
        else { Add-Task $title 'cmd' ("winget install --id `"$($p.id)`" -e --silent --accept-package-agreements --accept-source-agreements") }
    }
    $script:Checked.Clear()
    foreach ($cb in $script:ProgBoxes) { $cb.IsChecked = $false }
}
function Get-ProgKey($p) { if ($p.office) { $p.office } else { $p.id } }

function Show-Ask([string]$title, [string]$label) {
    $d = New-Object System.Windows.Window
    $d.Title = $title; $d.Owner = $win; $d.SizeToContent = 'WidthAndHeight'; $d.ResizeMode = 'NoResize'
    $d.WindowStartupLocation = 'CenterOwner'
    Dyn $d ([System.Windows.Window]::BackgroundProperty) 'panel' | Out-Null
    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = '18'; $sp.Width = 380
    [void]$sp.Children.Add((New-Text $label))
    $tb = New-Object System.Windows.Controls.TextBox; $tb.Margin = '0,6,0,12'
    [void]$sp.Children.Add($tb)
    $bp = New-Object System.Windows.Controls.StackPanel; $bp.Orientation = 'Horizontal'; $bp.HorizontalAlignment = 'Right'
    $ok = New-Btn (T 'dlg_ok') 'Accent' $d { $this.DataContext.DialogResult = $true }
    $ok.IsDefault = $true
    $cancel = New-Btn (T 'dlg_cancel') 'Ghost' $d { $this.DataContext.DialogResult = $false }
    $cancel.Margin = '8,0,0,0'; $cancel.IsCancel = $true
    [void]$bp.Children.Add($ok); [void]$bp.Children.Add($cancel)
    [void]$sp.Children.Add($bp)
    $d.Content = $sp.psobject.BaseObject
    $d.Add_SourceInitialized({
        try {
            $h = (New-Object System.Windows.Interop.WindowInteropHelper $this).Handle
            $v = [int]($script:Theme -eq 'oscuro')
            [void][MaxiTool.Native]::DwmSetWindowAttribute($h, 20, [ref]$v, 4)
        } catch {}
    })
    $d.Add_ContentRendered({ $tb.Focus() })
    if ($d.ShowDialog()) { return $tb.Text.Trim() }
    return $null
}

# ---------------------------------------------------------------- páginas
function Build-Info {
    $sp = New-Page (T 'info_title') (T 'info_sub')
    $row = New-Object System.Windows.Controls.WrapPanel
    $scan = New-Btn (T 'info_scan') 'Accent' $null {
        $s = if ($script:Lang -eq 'en') { $MT_INFO_SCRIPT_EN } else { $MT_INFO_SCRIPT }
        Add-Task (T 'info_task') 'ps' $s
    }
    $ms = New-Btn (T 'info_msinfo') 'Ghost' $null { Add-Task 'msinfo32' 'cmd' 'start msinfo32' }
    $bat = New-Btn (T 'info_battery') 'Ghost' $null {
        $out = '%USERPROFILE%\Desktop\' + (T 'info_battery_file')
        Add-Task (T 'info_battery_task') 'cmd' "powercfg /batteryreport /output `"$out`" && start `"`" `"$out`""
    }
    $ms.Margin = '8,0';
    foreach ($b in $scan, $ms, $bat) { [void]$row.Children.Add($b) }
    [void]$sp.Children.Add($row)
    $hint = New-Text (T 'info_hint') 13 'muted'; $hint.Margin = '0,12,0,0'
    [void]$sp.Children.Add($hint)
    $sp
}

function Build-Install {
    $sp = New-Page (T 'install_title') (T 'install_sub')
    $row = New-Object System.Windows.Controls.WrapPanel
    $row.Margin = '0,0,0,6'
    $b1 = New-Btn (T 'inst_selected') 'Accent' $null { Install-Selected }
    $b2 = New-Btn (T 'inst_all') 'Ghost' $null { foreach ($cb in $script:ProgBoxes) { $cb.IsChecked = $true } }
    $b3 = New-Btn (T 'inst_none') 'Ghost' $null { foreach ($cb in $script:ProgBoxes) { $cb.IsChecked = $false } }
    $b4 = New-Btn (T 'inst_search') 'Ghost' $null {
        $term = Show-Ask (T 'inst_search_title') (T 'inst_search_label')
        if ($term) {
            $safe = $term.Replace('"', '')
            Add-Task (F (T 'inst_search_task') @{ term = $safe }) 'cmd' "winget search `"$safe`" --accept-source-agreements"
        }
    }
    $b2.Margin = '8,0,0,0'; $b3.Margin = '8,0'
    foreach ($b in $b1, $b2, $b3, $b4) { [void]$row.Children.Add($b) }
    [void]$sp.Children.Add($row)

    $list = New-Object System.Windows.Controls.StackPanel
    $script:ProgBoxes = New-Object System.Collections.ArrayList
    $cats = [ordered]@{}
    foreach ($p in $MT_PROGRAMS) {
        if (-not $cats.Contains($p.categoria)) { $cats[$p.categoria] = New-Object System.Collections.ArrayList }
        [void]$cats[$p.categoria].Add($p)
    }
    foreach ($cat in $cats.Keys) {
        $catTxt = if ($script:Lang -eq 'en' -and $MT_CATEGORIES_EN.ContainsKey($cat)) { $MT_CATEGORIES_EN[$cat] } else { $cat }
        [void]$list.Children.Add((New-Cat $catTxt))
        $g = New-Grid 3
        foreach ($p in $cats[$cat]) {
            $c = New-Card; $c.Padding = '10,8'
            $cb = New-Object System.Windows.Controls.CheckBox
            $cb.Content = $p.nombre
            $cb.Tag = (Get-ProgKey $p)
            $cb.IsChecked = $script:Checked.Contains($cb.Tag)
            $cb.Add_Checked({ [void]$script:Checked.Add($this.Tag) })
            $cb.Add_Unchecked({ [void]$script:Checked.Remove($this.Tag) })
            [void]$script:ProgBoxes.Add($cb)
            $cell = New-Object System.Windows.Controls.StackPanel
            [void]$cell.Children.Add($cb)
            if ($p.id) {   # el ID de winget debajo del nombre (ej. Google.Chrome)
                $idTxt = New-Text $p.id 11.5 'muted'
                $idTxt.Margin = '20,1,0,0'
                [void]$cell.Children.Add($idTxt)
            }
            $c.Child = $cell
            [void]$g.Children.Add($c)
        }
        [void]$list.Children.Add($g)
    }
    [void]$sp.Children.Add($list)
    $sp
}

function Build-Optim {
    $sp = New-Page (T 'opt_title') (T 'opt_sub')
    $row = New-Object System.Windows.Controls.StackPanel; $row.Orientation = 'Horizontal'
    [void]$row.Children.Add((New-Btn (T 'opt_quick') 'Accent' $null { Invoke-QuickOptim }))
    $info = New-Text (F (T 'opt_quick_info') @{ n = $MT_QUICK_OPTIM.Count }) 13 'muted'
    $info.VerticalAlignment = 'Center'
    [void]$row.Children.Add($info)
    [void]$sp.Children.Add($row)
    foreach ($grupo in @(@('opt_recommended', $false), @('opt_advanced', $true))) {
        [void]$sp.Children.Add((New-Cat (T $grupo[0])))
        $g = New-Grid 2
        foreach ($o in $MT_OPTIMS) {
            if (($MT_ADVANCED -contains $o.nombre) -ne $grupo[1]) { continue }
            $txt = Get-OptimText $o
            $btns = @(New-Btn (T 'opt_run') 'Accent' $o { Invoke-Optim $this.DataContext $false })
            if ($o.deshacer) { $btns += New-Btn (T 'opt_undo') 'Ghost' $o { Invoke-Optim $this.DataContext $true } }
            [void]$g.Children.Add((New-InfoCard $txt[0] $txt[1] $btns))
        }
        [void]$sp.Children.Add($g)
    }
    $sp
}

function Build-Quick {
    $sp = New-Page (T 'custom_title') (T 'custom_sub')
    $g = New-Grid 2
    foreach ($c in $MT_QUICK_ACCESS) {
        $item = @{} + $c
        if ($script:Lang -eq 'en' -and $MT_QUICK_ACCESS_EN.ContainsKey($c.nombre)) {
            foreach ($k in $MT_QUICK_ACCESS_EN[$c.nombre].Keys) { $item[$k] = $MT_QUICK_ACCESS_EN[$c.nombre][$k] }
        }
        $b = New-Btn (T 'opt_run') 'Accent' $item {
            $it = $this.DataContext
            if ($it.confirmar -and [System.Windows.MessageBox]::Show($win, $it.confirmar, 'MaxiTool', 'YesNo', 'Warning') -ne 'Yes') { return }
            Add-Task $it.nombre $it.tipo $it.cmd
        }
        [void]$g.Children.Add((New-InfoCard $item.nombre $item.desc @($b)))
    }
    [void]$sp.Children.Add($g)
    $sp
}

function Build-Update {
    $sp = New-Page (T 'upd_title') (T 'upd_sub')
    $modos = @(
        @{ n = 'upd_rec'; d = 'upd_rec_desc'; s = $MT_WU_RECOMMENDED; st = 'Accent'; c = $null },
        @{ n = 'upd_def'; d = 'upd_def_desc'; s = $MT_WU_DEFAULT; st = 'Ghost'; c = $null },
        @{ n = 'upd_off'; d = 'upd_off_desc'; s = $MT_WU_DISABLE; st = 'Danger'; c = 'upd_off_confirm' }
    )
    foreach ($m in $modos) {
        $b = New-Btn (T 'upd_apply') $m.st $m {
            $m = $this.DataContext
            if ($m.c -and [System.Windows.MessageBox]::Show($win, (T $m.c), 'MaxiTool', 'YesNo', 'Warning') -ne 'Yes') { return }
            $en = if ($script:Lang -eq 'en') { "`$EN = `$true`n" } else { "`$EN = `$false`n" }
            Add-Task (F (T 'upd_task') @{ mode = (T $m.n) }) 'ps' ($en + $m.s)
        }
        [void]$sp.Children.Add((New-InfoCard (T $m.n) (T $m.d) @($b)))
    }
    $sp
}

function Get-SupportName([string]$name) {
    if ($script:Lang -ne 'en') { return $name }
    $name.Replace(' / soporte', ' / support').Replace(' - soporte', ' - support').Replace('centro de descargas', 'download center').Replace('drivers y manuales', 'drivers and manuals')
}

function Build-Drivers {
    $sp = New-Page (T 'drivers_title') (T 'drivers_sub')
    $script:DrvBtn = @{}; $script:DrvDesc = @{}
    $detect = New-Btn (T 'drv_detect') 'Accent' $null {
        $script:DrvStatus.Text = T 'drv_detecting'
        Start-Bg {
            $cs = Get-CimInstance Win32_ComputerSystem
            [pscustomobject]@{
                fabricante = "$($cs.Manufacturer)".Trim(); modelo = "$($cs.Model)".Trim()
                gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name)".Trim() })
                problemas = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.Status -in 'Error', 'Degraded', 'Unknown' }).Count
            }
        } { param($r) Show-Drivers ($r | Select-Object -First 1) $true }
    }
    $detect.HorizontalAlignment = 'Left'
    [void]$sp.Children.Add($detect)
    $script:DrvStatus = New-Text (T 'drv_hint') 13 'muted'
    $script:DrvStatus.Margin = '0,8,0,8'
    [void]$sp.Children.Add($script:DrvStatus)

    $en = $script:Lang -eq 'en'
    $cards = @(
        @{ k = 'nvidia'; t = 'NVIDIA App'; d = (T 'drv_nvidia_desc'); b = (T 'drv_open_web'); a = { Start-Process $MT_NVIDIA_URL } },
        @{ k = 'amd'; t = 'AMD Software: Adrenalin'; d = (T 'drv_amd_desc'); b = (T 'drv_open_web'); a = { Start-Process $MT_AMD_URL } },
        @{ k = 'intel'; t = 'Intel Driver & Support Assistant'; d = (T 'drv_intel_desc'); b = (T 'drv_install')
           a = { Add-Task (T 'drv_intel_task') 'cmd' 'winget install --id "Intel.IntelDriverAndSupportAssistant" -e --silent --accept-package-agreements --accept-source-agreements' } },
        @{ k = 'support'; t = (T 'drv_support'); d = (T 'drv_support_desc'); b = (T 'drv_open_web')
           a = { if ($script:DrvSupportUrl) { Start-Process $script:DrvSupportUrl } else { [void][System.Windows.MessageBox]::Show($win, (T 'drv_support_first'), 'MaxiTool') } } },
        @{ k = 'optional'; t = (T 'drv_optional'); d = (T 'drv_optional_desc'); b = (T 'drv_open')
           a = { Add-Task (T 'drv_optional') 'cmd' 'start ms-settings:windowsupdate-optionalupdates' } },
        @{ k = 'devmgr'; t = (T 'drv_devmgr'); d = (T 'drv_devmgr_desc'); b = (T 'drv_open'); a = { Add-Task (T 'drv_devmgr') 'cmd' 'start devmgmt.msc' } },
        @{ k = 'problems'; t = (T 'drv_problems'); d = (T 'drv_problems_desc'); b = (T 'drv_check')
           a = { Add-Task (T 'drv_problems') 'ps' $(if ($script:Lang -eq 'en') { $MT_DRIVER_PROBLEMS_SCRIPT_EN } else { $MT_DRIVER_PROBLEMS_SCRIPT }) } },
        @{ k = 'backup'; t = (T 'drv_backup'); d = (T 'drv_backup_desc'); b = (T 'drv_copy')
           a = { Add-Task (T 'drv_backup') 'ps' $(if ($script:Lang -eq 'en') { $MT_DRIVER_BACKUP_SCRIPT_EN } else { $MT_DRIVER_BACKUP_SCRIPT }) } }
    )
    $g = New-Grid 2
    foreach ($c in $cards) {
        $b = New-Btn $c.b 'Ghost' $c { & $this.DataContext.a }
        $card = New-InfoCard $c.t $c.d @($b)
        $script:DrvBtn[$c.k] = $b
        $script:DrvDesc[$c.k] = $card.Child.Children[0].Children[1]
        [void]$g.Children.Add($card)
    }
    [void]$sp.Children.Add($g)
    $script:DrvSupportUrl = $null
    if ($script:DrvData) { Show-Drivers $script:DrvData $false }
    $sp
}

function Show-Drivers($data, [bool]$log) {
    if (-not $data) { $script:DrvStatus.Text = T 'drv_fail'; return }
    $script:DrvData = $data
    $gpus = @($data.gpus)
    $low = ($gpus -join ' ').ToLower()
    $words = @{ nvidia = @('nvidia', 'geforce', 'rtx', 'gtx', 'quadro'); amd = @('amd', 'radeon'); intel = @('intel') }
    foreach ($k in $words.Keys) {
        $hit = $false; foreach ($w in $words[$k]) { if ($low.Contains($w)) { $hit = $true } }
        $script:DrvBtn[$k].Style = $win.Resources[$(if ($hit) { 'Accent' } else { 'Ghost' })]
    }
    $fab = [string]$data.fabricante
    $script:DrvSupportUrl = $null
    foreach ($k in $MT_SUPPORT_PAGES.Keys) {
        if ($fab.ToLower().Contains($k)) {
            $script:DrvSupportUrl = $MT_SUPPORT_PAGES[$k][1]
            $script:DrvBtn['support'].Style = $win.Resources['Accent']
            $script:DrvDesc['support'].Text = F (T 'drv_support_found') @{ name = (Get-SupportName $MT_SUPPORT_PAGES[$k][0]); fab = $fab }
            break
        }
    }
    if (-not $script:DrvSupportUrl) {
        $script:DrvBtn['support'].Style = $win.Resources['Ghost']
        $script:DrvDesc['support'].Text = F (T 'drv_support_unknown') @{ fab = $(if ($fab) { $fab } else { '?' }) }
    }
    $info = @{ gpus = $(if ($gpus) { $gpus -join ', ' } else { '—' }); fab = $fab; model = $data.modelo; prob = $data.problemas }
    $script:DrvStatus.Text = F (T 'drv_status') $info
    if ($log) {
        Write-Console 'title' (F (T 'drv_log') $info)
        Write-Console 'line' (T 'drv_log_hint')
    }
}

# ---------------------------------------------------------------- estructura de la ventana
$root = New-Object System.Windows.Controls.Grid
$root.ColumnDefinitions.Add((New-ColDef ([System.Windows.GridLength]::new(230))))
$root.ColumnDefinitions.Add((New-ColDef ([System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star))))
Dyn $root ([System.Windows.Controls.Panel]::BackgroundProperty) 'panel' | Out-Null

# barra lateral
$side = New-Object System.Windows.Controls.DockPanel
Dyn $side ([System.Windows.Controls.Panel]::BackgroundProperty) 'sidebar' | Out-Null
$top = New-Object System.Windows.Controls.StackPanel
[System.Windows.Controls.DockPanel]::SetDock($top, 'Top')
$brand = New-Text 'MaxiTool' 20 'text' 'SemiBold'; $brand.Margin = '20,20,0,0'
$by = New-Text "by maxitolab  ·  v$MT_VERSION" 11.5 'muted'; $by.Margin = '20,0,0,18'
[void]$top.Children.Add($brand); [void]$top.Children.Add($by)
$NAV = [ordered]@{ info = 'nav_info'; install = 'nav_install'; optim = 'nav_optim'; custom = 'nav_custom'; update = 'nav_update'; drivers = 'nav_drivers' }
$script:NavBtns = @{}
foreach ($k in $NAV.Keys) {
    $b = New-Btn (T $NAV[$k]) 'Nav' $k { Show-Page $this.DataContext }
    $script:NavBtns[$k] = $b
    [void]$top.Children.Add($b)
}
$bottom = New-Object System.Windows.Controls.StackPanel
$bottom.Margin = '0,0,0,12'
[System.Windows.Controls.DockPanel]::SetDock($bottom, 'Bottom')
$script:LangBtn = New-Btn (T 'lang_button') 'Side' $null { Switch-Lang }
$script:ThemeBtn = New-Btn (T 'theme_to_light') 'Side' $null { Switch-Theme }
$script:AdminLbl = New-Text (T 'admin_yes') 12 'green'; $script:AdminLbl.Margin = '26,6,0,0'
foreach ($x in $script:LangBtn, $script:ThemeBtn, $script:AdminLbl) { [void]$bottom.Children.Add($x) }
[void]$side.Children.Add($bottom)
[void]$side.Children.Add($top)
$side.LastChildFill = $false
[void]$root.Children.Add($side)

# contenido + consola
$right = New-Object System.Windows.Controls.Grid
$right.RowDefinitions.Add((New-RowDef ([System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)) 260))
$right.RowDefinitions.Add((New-RowDef ([System.Windows.GridLength]::Auto) 0))
$right.RowDefinitions.Add((New-RowDef ([System.Windows.GridLength]::new(200)) 110))
[System.Windows.Controls.Grid]::SetColumn($right, 1)

$pageHost = New-Object System.Windows.Controls.ContentControl
[void]$right.Children.Add($pageHost)

$split = New-Object System.Windows.Controls.GridSplitter
$split.Height = 6; $split.HorizontalAlignment = 'Stretch'; $split.ResizeDirection = 'Rows'
Dyn $split ([System.Windows.Controls.Control]::BackgroundProperty) 'bg' | Out-Null
[System.Windows.Controls.Grid]::SetRow($split, 1)
[void]$right.Children.Add($split)

$cons = New-Object System.Windows.Controls.DockPanel
Dyn $cons ([System.Windows.Controls.Panel]::BackgroundProperty) 'bg' | Out-Null
[System.Windows.Controls.Grid]::SetRow($cons, 2)
$bar = New-Object System.Windows.Controls.DockPanel
$bar.Margin = '10,4,10,6'
[System.Windows.Controls.DockPanel]::SetDock($bar, 'Top')
$barBtns = New-Object System.Windows.Controls.StackPanel; $barBtns.Orientation = 'Horizontal'
[System.Windows.Controls.DockPanel]::SetDock($barBtns, 'Right')
$script:BtnStop = New-Btn (T 'con_stop') 'Danger' $null { Stop-CurrentTask }
$script:BtnCancel = New-Btn (T 'con_cancel') 'Ghost' $null { Clear-TaskQueue }
$script:BtnClear = New-Btn (T 'con_clear') 'Ghost' $null { $script:ConPara.Inlines.Clear() }
foreach ($b in $script:BtnStop, $script:BtnCancel, $script:BtnClear) { $b.Padding = '12,5'; $b.Margin = '6,0,0,0'; [void]$barBtns.Children.Add($b) }
[void]$bar.Children.Add($barBtns)
[void]$bar.Children.Add($statusText)
[void]$cons.Children.Add($bar)
$conBorder = New-Object System.Windows.Controls.Border
$conBorder.Margin = '10,0,10,10'; $conBorder.CornerRadius = 0; $conBorder.Child = $console
Dyn $conBorder ([System.Windows.Controls.Border]::BackgroundProperty) 'console_bg' | Out-Null
[void]$cons.Children.Add($conBorder)
[void]$right.Children.Add($cons)
[void]$root.Children.Add($right)
$win.Content = $root.psobject.BaseObject

# ---------------------------------------------------------------- navegación, idioma y tema
$script:Pages = @{}
function Build-Pages {
    $script:Pages = @{
        info = New-Scroll (Build-Info); install = New-Scroll (Build-Install); optim = New-Scroll (Build-Optim)
        custom = New-Scroll (Build-Quick); update = New-Scroll (Build-Update); drivers = New-Scroll (Build-Drivers)
    }
}
function Show-Page([string]$key) {
    $script:CurrentPage = $key
    $pageHost.Content = $script:Pages[$key].psobject.BaseObject
    foreach ($k in $script:NavBtns.Keys) {
        $script:NavBtns[$k].Style = $win.Resources[$(if ($k -eq $key) { 'NavOn' } else { 'Nav' })]
    }
}
function Switch-Lang {
    $script:Lang = if ($script:Lang -eq 'es') { 'en' } else { 'es' }
    foreach ($k in $NAV.Keys) { $script:NavBtns[$k].Content = T $NAV[$k] }
    $script:LangBtn.Content = T 'lang_button'
    $script:ThemeBtn.Content = T $(if ($script:Theme -eq 'oscuro') { 'theme_to_light' } else { 'theme_to_dark' })
    $script:AdminLbl.Text = T 'admin_yes'
    $script:BtnStop.Content = T 'con_stop'; $script:BtnCancel.Content = T 'con_cancel'; $script:BtnClear.Content = T 'con_clear'
    Update-Status
    Build-Pages
    Show-Page $script:CurrentPage
}
function Switch-Theme {
    Set-Theme $(if ($script:Theme -eq 'oscuro') { 'claro' } else { 'oscuro' })
    $script:ThemeBtn.Content = T $(if ($script:Theme -eq 'oscuro') { 'theme_to_light' } else { 'theme_to_dark' })
}

Build-Pages
Show-Page 'info'
Update-Status

$win.Add_Closed({
    $poll.Stop()
    Stop-CurrentTask
    try { $script:WorkerPs.Stop(); $script:WorkerPs.Dispose(); $script:WorkerRs.Close() } catch {}
})

[void]$win.ShowDialog()
