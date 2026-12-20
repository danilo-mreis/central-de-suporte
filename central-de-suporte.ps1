# ============================================================
#  Central de Suporte — Danilo Machado Reis
#  Ferramenta em PowerShell para o dia a dia do suporte técnico:
#  inventário do PC, teste de rede, espaço em disco,
#  programas instalados e relatório completo em HTML.
#  Uso: clique com o botão direito > Executar com o PowerShell
# ============================================================

function Titulo($texto) {
    Write-Host ""
    Write-Host "===== $texto =====" -ForegroundColor Cyan
}

function Inventario {
    $sistema = Get-CimInstance Win32_OperatingSystem
    $pc      = Get-CimInstance Win32_ComputerSystem
    $cpu     = Get-CimInstance Win32_Processor | Select-Object -First 1
    $video   = Get-CimInstance Win32_VideoController | Select-Object -First 1

    Titulo "COMPUTADOR"
    Write-Host "Nome do PC .....: $($pc.Name)"
    Write-Host "Fabricante .....: $($pc.Manufacturer) $($pc.Model)"
    Write-Host "Windows ........: $($sistema.Caption) (versão $($sistema.Version))"
    Write-Host "Usuário ........: $($env:USERNAME)"
    Write-Host "Processador ....: $($cpu.Name.Trim())"
    Write-Host "Núcleos ........: $($cpu.NumberOfCores) físicos / $($cpu.NumberOfLogicalProcessors) threads"
    Write-Host "Memória RAM ....: $([math]::Round($pc.TotalPhysicalMemory / 1GB, 1)) GB"
    Write-Host "Placa de vídeo .: $($video.Name)"
}

function Discos {
    Titulo "DISCOS"
    $discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
    foreach ($disco in $discos) {
        $totalGB  = [math]::Round($disco.Size / 1GB, 0)
        $livreGB  = [math]::Round($disco.FreeSpace / 1GB, 0)
        $uso      = [math]::Round((1 - $disco.FreeSpace / $disco.Size) * 100, 0)
        $alerta   = if ($uso -ge 90) { "  <-- ALERTA: disco quase cheio!" } else { "" }
        Write-Host "Unidade $($disco.DeviceID) .....: $totalGB GB total, $livreGB GB livres ($uso% usado)$alerta"
    }
}

function TesteRede {
    Titulo "TESTE DE REDE"
    $alvos = @(
        @{ Nome = "Roteador (gateway)"; Endereco = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" |
            Sort-Object RouteMetric | Select-Object -First 1).NextHop },
        @{ Nome = "Internet (Google DNS)"; Endereco = "8.8.8.8" },
        @{ Nome = "Site (google.com)"; Endereco = "google.com" }
    )
    foreach ($alvo in $alvos) {
        if (-not $alvo.Endereco) {
            Write-Host "$($alvo.Nome): não encontrado"
            continue
        }
        $ok = Test-Connection -ComputerName $alvo.Endereco -Count 2 -Quiet
        $status = if ($ok) { "OK" } else { "SEM RESPOSTA" }
        Write-Host "$($alvo.Nome) [$($alvo.Endereco)]: $status"
    }
}

function Programas {
    Titulo "PROGRAMAS INSTALADOS"
    $chaves = @(
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    Get-ItemProperty $chaves -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName } |
        Sort-Object DisplayName |
        ForEach-Object { Write-Host "- $($_.DisplayName) $($_.DisplayVersion)" }
}

function Relatorio {
    $data = Get-Date -Format "yyyy-MM-dd_HHmm"
    $arquivo = Join-Path $env:USERPROFILE "Desktop\relatorio-suporte-$data.html"

    $sistema = Get-CimInstance Win32_OperatingSystem
    $pc      = Get-CimInstance Win32_ComputerSystem
    $cpu     = Get-CimInstance Win32_Processor | Select-Object -First 1

    $linhasDiscos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
        $totalGB = [math]::Round($_.Size / 1GB, 0)
        $livreGB = [math]::Round($_.FreeSpace / 1GB, 0)
        "<tr><td>$($_.DeviceID)</td><td>$totalGB GB</td><td>$livreGB GB livres</td></tr>"
    }

    $html = @"
<!DOCTYPE html>
<html lang="pt-BR">
<head><meta charset="utf-8"><title>Relatório de Suporte</title>
<style>body{font-family:Segoe UI,Arial,sans-serif;margin:40px;color:#222}
h1{color:#0b5cad}table{border-collapse:collapse}td{border:1px solid #ccc;padding:6px 12px}</style>
</head>
<body>
<h1>Relatório de Suporte — $($pc.Name)</h1>
<p>Gerado em $(Get-Date -Format "dd/MM/yyyy HH:mm") por $($env:USERNAME)</p>
<table>
<tr><td><b>Computador</b></td><td>$($pc.Manufacturer) $($pc.Model)</td></tr>
<tr><td><b>Windows</b></td><td>$($sistema.Caption) (versão $($sistema.Version))</td></tr>
<tr><td><b>Processador</b></td><td>$($cpu.Name.Trim())</td></tr>
<tr><td><b>Memória RAM</b></td><td>$([math]::Round($pc.TotalPhysicalMemory / 1GB, 1)) GB</td></tr>
</table>
<h2>Discos</h2>
<table>$($linhasDiscos -join "`n")</table>
</body>
</html>
"@

    $html | Out-File -FilePath $arquivo -Encoding utf8
    Write-Host ""
    Write-Host "Relatório salvo em: $arquivo" -ForegroundColor Green
    Start-Process $arquivo
}

# ---------------- Menu principal ----------------
do {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "  CENTRAL DE SUPORTE - Danilo Reis"   -ForegroundColor Cyan
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "  1 - Inventário do computador"
    Write-Host "  2 - Espaço em disco (com alerta)"
    Write-Host "  3 - Teste de rede"
    Write-Host "  4 - Programas instalados"
    Write-Host "  5 - Gerar relatório completo (HTML)"
    Write-Host "  0 - Sair"
    $opcao = Read-Host "Escolha uma opção"

    switch ($opcao) {
        "1" { Inventario }
        "2" { Discos }
        "3" { TesteRede }
        "4" { Programas }
        "5" { Relatorio }
        "0" { Write-Host "Até logo!" }
        default { Write-Host "Opção inválida." -ForegroundColor Yellow }
    }
} while ($opcao -ne "0")
