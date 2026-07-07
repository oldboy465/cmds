# ==============================================================================
# AUDITORIA COMPLETA DE HARDWARE E SISTEMA PARA IA / DEPLOYMENT
# Arquivo: Auditoria_Hardware.ps1
# Compatibilidade: Windows 10 e Windows 11 (Windows PowerShell 5.1+)
# ==============================================================================

$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$report = New-Object System.Collections.Generic.List[string]

function Add-Section {
    param([string]$Title)
    $report.Add("==============================")
    $report.Add($Title.ToUpper())
    $report.Add("==============================")
}

function Safe-Get {
    param([scriptblock]$Block, [string]$Fallback = "N/D")
    try {
        $result = & $Block
        if ($null -eq $result -or $result -eq "") { return $Fallback }
        return $result
    } catch {
        return $Fallback
    }
}

Clear-Host
Write-Host "=============================================================================="
Write-Host "                     GERADOR DE RELATORIO DO COMPUTADOR"
Write-Host "=============================================================================="
Write-Host ""
Write-Host "Escolha uma opcao:"
Write-Host ""
Write-Host "[1] Gerar relatorio COMPLETO (incluindo informacoes de Rede)"
Write-Host "[2] Gerar relatorio SEM informacoes de Rede"
Write-Host ""
$opcaoRede = Read-Host "Digite a opcao (1 ou 2)"
$incluirRede = $true
if ($opcaoRede -eq "2") { $incluirRede = $false }

Write-Host ""
Write-Host "Coletando dados do sistema... Por favor, aguarde."
Write-Host ""

# Variaveis reaproveitadas mais adiante (secao 12)
$g_memTotalGB   = "N/D"
$g_memFreeGB    = "N/D"
$g_cpuCores     = "N/D"
$g_cpuThreads   = "N/D"
$g_virtFirmware = "N/D"

# 1. SISTEMA OPERACIONAL
Add-Section "Sistema Operacional"
try {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
    $uptime = (Get-Date) - $os.LastBootUpTime

    $report.Add("Nome: $($os.Caption)")
    $report.Add("Versao: $($os.Version)")
    $report.Add("Build: $($os.BuildNumber)")
    $report.Add("Arquitetura: $($os.OSArchitecture)")
    $report.Add("Data de instalacao: $($os.InstallDate)")
    $report.Add("Idioma: $($os.MUILanguages -join ', ')")
    $report.Add("Tempo ligado (uptime): $($uptime.Days) dias, $($uptime.Hours) horas, $($uptime.Minutes) minutos")
    $report.Add("Diretorio do Windows: $($os.WindowsDirectory)")
    $report.Add("Nome do computador: $env:COMPUTERNAME")
    $report.Add("Fabricante do sistema: $($cs.Manufacturer)")
    $report.Add("Modelo: $($cs.Model)")
} catch {
    $report.Add("Erro ao coletar dados do SO: $($_.Exception.Message)")
}
$report.Add("")

# 2. PROCESSADOR
Add-Section "Processador"
try {
    $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
    $report.Add("Fabricante: $($cpu.Manufacturer)")
    $report.Add("Modelo: $($cpu.Name.Trim())")
    $report.Add("Clock base: $($cpu.MaxClockSpeed) MHz")
    $report.Add("Clock atual: $($cpu.CurrentClockSpeed) MHz")
    $report.Add("Numero de nucleos fisicos: $($cpu.NumberOfCores)")
    $report.Add("Numero de threads: $($cpu.NumberOfLogicalProcessors)")
    $report.Add("Cache L2: $([Math]::Round($cpu.L2CacheSize / 1024, 2)) MB")
    $report.Add("Cache L3: $([Math]::Round($cpu.L3CacheSize / 1024, 2)) MB")
    $report.Add("Socket: $($cpu.SocketDesignation)")

    $g_cpuCores   = $cpu.NumberOfCores
    $g_cpuThreads = $cpu.NumberOfLogicalProcessors
} catch {
    $report.Add("Erro ao coletar dados do Processador: $($_.Exception.Message)")
}
$report.Add("")

# 3. MEMORIA RAM
Add-Section "Memoria RAM"
try {
    $memComp = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
    $memOs   = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $slots   = Get-CimInstance Win32_PhysicalMemory -ErrorAction Stop

    $totalGB = [Math]::Round($memComp.TotalPhysicalMemory / 1GB, 2)
    $freeGB  = [Math]::Round($memOs.FreePhysicalMemory / 1MB, 2)

    $report.Add("Quantidade total: $totalGB GB")
    $report.Add("Quantidade disponivel: $freeGB GB")
    $report.Add("Numero de modulos: $($slots.Count)")

    foreach ($slot in $slots) {
        $type = switch ($slot.SMBIOSMemoryType) {
            26      { "DDR4" }
            34      { "DDR5" }
            24      { "DDR3" }
            default { "Outra" }
        }
        $report.Add("  - Slot: $($slot.DeviceLocator) | Capacidade: $([Math]::Round($slot.Capacity / 1GB, 2)) GB | Frequencia: $($slot.Speed) MHz | Tipo: $type | Fabricante: $($slot.Manufacturer)")
    }

    $g_memTotalGB = $totalGB
    $g_memFreeGB  = $freeGB
} catch {
    $report.Add("Erro ao coletar dados da RAM: $($_.Exception.Message)")
}
$report.Add("")

# 4. PLACA-MAE
Add-Section "Placa-mae"
try {
    $bb   = Get-CimInstance Win32_BaseBoard -ErrorAction Stop
    $bios = Get-CimInstance Win32_Bios -ErrorAction Stop

    $report.Add("Fabricante: $($bb.Manufacturer)")
    $report.Add("Modelo: $($bb.Product)")
    $report.Add("Serial: $($bb.SerialNumber)")
    $report.Add("Versao da BIOS: $($bios.SMBIOSBIOSVersion)")
    $report.Add("Fabricante da BIOS: $($bios.Manufacturer)")
    $report.Add("Data da BIOS: $($bios.ReleaseDate)")
} catch {
    $report.Add("Erro ao coletar dados da Placa-mae: $($_.Exception.Message)")
}
$report.Add("")

# 5. GPU E MONITORES
Add-Section "GPU e Monitores"
try {
    $gpus = Get-CimInstance Win32_VideoController -ErrorAction Stop
    foreach ($gpu in $gpus) {
        $vram = "Dinamica/N/D"
        if ($gpu.AdapterRAM) { $vram = "$([Math]::Round($gpu.AdapterRAM / 1GB, 2)) GB" }

        $report.Add("Nome: $($gpu.Name)")
        $report.Add("Fabricante: $($gpu.AdapterCompatibility)")
        $report.Add("VRAM: $vram")
        $report.Add("Driver: $($gpu.InstalledDisplayDrivers)")
        $report.Add("Versao: $($gpu.DriverVersion)")
        $report.Add("Data do driver: $($gpu.DriverDate)")
        $report.Add(("-" * 20))
    }

    $monitors = Get-CimInstance Win32_DesktopMonitor -ErrorAction Stop
    $report.Add("Quantidade de Monitores: $($monitors.Count)")
} catch {
    $report.Add("Erro ao coletar dados de Video: $($_.Exception.Message)")
}
$report.Add("")

# 6. ARMAZENAMENTO
Add-Section "Armazenamento"
try {
    $disks = Get-PhysicalDisk -ErrorAction SilentlyContinue
    if (-not $disks) { $disks = Get-CimInstance Win32_DiskDrive -ErrorAction Stop }

    foreach ($d in $disks) {
        $name = if ($d.FriendlyName) { $d.FriendlyName } else { $d.Model }
        $sizeGB = [Math]::Round($d.Size / 1GB, 2)
        $report.Add("Disco Fisico: $name | Tipo: $($d.MediaType) | Bus: $($d.BusType) | Tam: $sizeGB GB | Status: $($d.HealthStatus)")
    }

    $vols = Get-Volume -ErrorAction Stop | Where-Object { $_.DriveLetter }
    foreach ($v in $vols) {
        $totalGBv = [Math]::Round($v.Size / 1GB, 2)
        $freeGBv  = [Math]::Round($v.SizeRemaining / 1GB, 2)
        $report.Add("Unidade Logica $($v.DriveLetter): | Sist. Arq: $($v.FileSystem) | Total: $totalGBv GB | Livre: $freeGBv GB")
    }
} catch {
    $report.Add("Erro ao coletar dados de Armazenamento: $($_.Exception.Message)")
}
$report.Add("")

# 7. DESEMPENHO
Add-Section "Desempenho"
try {
    $cpuPerf = Safe-Get { (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" -ErrorAction Stop).PercentProcessorTime }
    $memOs2  = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $totalMem = $memOs2.TotalVisibleMemorySize
    $freeMem  = $memOs2.FreePhysicalMemory
    $usedMem  = $totalMem - $freeMem

    $report.Add("Uso atual da CPU: $cpuPerf %")
    $report.Add("Uso da RAM: $([Math]::Round(($usedMem / $totalMem) * 100, 2)) %")
    $report.Add("Memoria livre: $([Math]::Round($freeMem / 1MB, 2)) GB")
    $report.Add("Memoria utilizada: $([Math]::Round($usedMem / 1MB, 2)) GB")
    $report.Add("Arquivo de paginacao (memoria virtual total): $([Math]::Round($memOs2.TotalVirtualMemorySize / 1MB, 2)) GB")
} catch {
    $report.Add("Erro ao avaliar desempenho: $($_.Exception.Message)")
}
$report.Add("")

# 8. PERIFERICOS
Add-Section "Perifericos"
try {
    Get-CimInstance Win32_Keyboard -ErrorAction SilentlyContinue | ForEach-Object { $report.Add("Teclado: $($_.Name)") }
    Get-CimInstance Win32_PointingDevice -ErrorAction SilentlyContinue | ForEach-Object { $report.Add("Mouse: $($_.Name)") }
    Get-CimInstance Win32_SoundDevice -ErrorAction SilentlyContinue | ForEach-Object { $report.Add("Audio: $($_.Name)") }
    Get-CimInstance Win32_Printer -ErrorAction SilentlyContinue | ForEach-Object { $report.Add("Impressora: $($_.Name)") }
} catch {
    $report.Add("Erro ao coletar perifericos: $($_.Exception.Message)")
}
$report.Add("")

# 9. ENERGIA
Add-Section "Energia"
try {
    $plan = Get-CimInstance -Namespace root\cimv2\power -ClassName Win32_PowerPlan -ErrorAction Stop | Where-Object { $_.IsActive }
    $report.Add("Plano de energia ativo: $($plan.ElementName)")
} catch {
    $report.Add("Plano de energia ativo: N/D")
}
try {
    $batt = Get-CimInstance Win32_Battery -ErrorAction Stop
    if ($batt) {
        $report.Add("Bateria: $($batt.Name) | Status: $($batt.Status)")
    } else {
        $report.Add("Bateria: Nao aplicavel (Desktop)")
    }
} catch {
    $report.Add("Bateria: Nao aplicavel (Desktop)")
}
$report.Add("")

# 10. SEGURANCA E VIRTUALIZACAO
Add-Section "Seguranca e Virtualizacao"
try {
    $tpm = Get-CimInstance -Namespace root\cimv2\Security\MicrosoftTpm -ClassName Win32_Tpm -ErrorAction Stop
    $tpmAtivo = if ($tpm -and $tpm.IsEnabled().IsEnabled) { "Sim" } else { "Nao" }
    $report.Add("TPM Ativo: $tpmAtivo")
} catch {
    $report.Add("TPM Ativo: N/D (nao foi possivel consultar)")
}
try {
    $sb = Confirm-SecureBootUEFI -ErrorAction Stop
    $report.Add("Secure Boot: $(if ($sb) { 'Ativo' } else { 'Inativo' })")
} catch {
    $report.Add("Secure Boot: Nao suportado / Nao verificavel neste modo de firmware")
}
try {
    $compInfo = Get-ComputerInfo -ErrorAction Stop
    $g_virtFirmware = $compInfo.HyperVRequirementVirtualizationInFirmwareEnabled
    $report.Add("Virtualizacao habilitada na BIOS/UEFI: $g_virtFirmware")
} catch {
    $report.Add("Virtualizacao habilitada na BIOS/UEFI: N/D")
}
$report.Add("")

# 11. REDE
if ($incluirRede) {
    Add-Section "Rede"
    try {
        $adapters = Get-NetAdapter -ErrorAction Stop | Where-Object { $_.Status -eq 'Up' }
        foreach ($a in $adapters) {
            $ip = Get-NetIPAddress -InterfaceIndex $a.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
            $ipAddr = if ($ip) { ($ip.IPAddress -join ', ') } else { "N/D" }
            $report.Add("Nome: $($a.Name) | Descricao: $($a.InterfaceDescription) | Status: $($a.Status) | Link: $($a.LinkSpeed) | IPv4: $ipAddr | MAC: $($a.MacAddress)")
        }
    } catch {
        $report.Add("Erro ao coletar dados de Rede: $($_.Exception.Message)")
    }
    $report.Add("")
}

# 12. RECURSOS PARA IA
Add-Section "Recursos para IA"
$report.Add("Total de RAM: $g_memTotalGB GB")
$report.Add("RAM disponivel: $g_memFreeGB GB")
$report.Add("Nucleos fisicos: $g_cpuCores")
$report.Add("Threads logicas: $g_cpuThreads")
$report.Add("Virtualizacao habilitada na BIOS/UEFI: $g_virtFirmware")
$report.Add("")
$report.Add("Observacao: para GPUs NVIDIA, use 'nvidia-smi' em um terminal para detalhes de VRAM/CUDA,")
$report.Add("pois o WMI nem sempre reporta a VRAM real de placas dedicadas modernas.")
$report.Add("")

Write-Host "Relatorio gerado com sucesso." -ForegroundColor Green
Write-Host ""

# ==============================================================================
# MENU DE SAIDA
# ==============================================================================
Write-Host "=============================================================================="
Write-Host "                          RELATORIO CONCLUIDO!"
Write-Host "=============================================================================="
Write-Host ""
Write-Host "Escolha o destino do relatorio:"
Write-Host ""
Write-Host "[1] Salvar como TXT no diretorio do script"
Write-Host "[2] Copiar para a area de transferencia"
Write-Host "[3] Fazer os dois"
Write-Host ""
$opcaoSaida = Read-Host "Digite a opcao (1, 2 ou 3)"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$fileName  = Join-Path $scriptDir "Relatorio_PC_$timestamp.txt"
$fullText  = $report -join "`r`n"

switch ($opcaoSaida) {
    "1" {
        [System.IO.File]::WriteAllText($fileName, $fullText, [System.Text.Encoding]::UTF8)
        Write-Host ""
        Write-Host "Relatorio salvo como: $fileName" -ForegroundColor Green
    }
    "2" {
        Set-Clipboard -Value $fullText
        Write-Host ""
        Write-Host "Relatorio copiado para a Area de Transferencia!" -ForegroundColor Green
    }
    "3" {
        [System.IO.File]::WriteAllText($fileName, $fullText, [System.Text.Encoding]::UTF8)
        Set-Clipboard -Value $fullText
        Write-Host ""
        Write-Host "Relatorio salvo como [$fileName] e copiado para a Area de Transferencia!" -ForegroundColor Green
    }
    default {
        Write-Host ""
        Write-Host "Nenhuma opcao valida selecionada. O relatorio nao foi salvo nem copiado."
    }
}

Write-Host ""
Read-Host "Pressione Enter para sair"