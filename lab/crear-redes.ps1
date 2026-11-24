# crear-redes.ps1 - Munio AAI
# Crea las redes de VirtualBox del laboratorio en cualquier portatil Windows.
# Uso: PowerShell como administrador ->  .\crear-redes.ps1
# Las redes internas (munio-confianza, munio-iot, munio-camaras, munio-invitados, munio-trunk)
# no hace falta crearlas: VirtualBox las crea al arrancar una VM que las use.

$ErrorActionPreference = "Continue"   # VBoxManage escribe su progreso por stderr
$vbox = Join-Path $env:ProgramFiles "Oracle\VirtualBox\VBoxManage.exe"
if (-not (Test-Path $vbox)) { throw "No encuentro VBoxManage en $vbox. Esta instalado VirtualBox?" }

# 1. Red NAT de la WAN ("Internet" del laboratorio)
$nat = & $vbox natnetwork list
if ($nat -match "Name:\s+munio-wan") {
    # Si existe con otro rango (por ejemplo 10.0.2.0/24), se corrige al del diseno
    & $vbox natnetwork modify --netname munio-wan --network "192.168.100.0/24" --dhcp on
    Write-Host "[OK] La red NAT munio-wan ya existia; rango fijado a 192.168.100.0/24."
} else {
    & $vbox natnetwork add --netname munio-wan --network "192.168.100.0/24" --enable --dhcp on
    Write-Host "[OK] Red NAT munio-wan creada (192.168.100.0/24)."
}

# 2. Adaptador solo anfitrion de gestion (10.10.10.2/24, sin DHCP)
$hostonly = & $vbox list hostonlyifs | Out-String
$bloques = $hostonly -split "(\r?\n){2,}" | Where-Object { $_ -match "Name:" }
$existente = $bloques | Where-Object { $_ -match "IPAddress:\s+10\.10\.10\.2\b" } | Select-Object -First 1

if ($existente) {
    $nombre = ([regex]::Match($existente, "Name:\s+(.+)")).Groups[1].Value.Trim()
    Write-Host "[OK] Ya hay un adaptador solo anfitrion con 10.10.10.2: $nombre"
} else {
    $antes = (& $vbox list hostonlyifs | Out-String) -split "\r?\n" | Where-Object { $_ -match "^Name:" }
    & $vbox hostonlyif create *> $null
    $despues = (& $vbox list hostonlyifs | Out-String) -split "\r?\n" | Where-Object { $_ -match "^Name:" }
    $nuevo = $despues | Where-Object { $antes -notcontains $_ } | Select-Object -First 1
    if (-not $nuevo) { throw "No se pudo crear el adaptador solo anfitrion." }
    $nombre = ($nuevo -replace "^Name:\s+", "").Trim()
    & $vbox hostonlyif ipconfig "$nombre" --ip 10.10.10.2 --netmask 255.255.255.0
    Write-Host "[OK] Adaptador creado: $nombre (10.10.10.2/24)."
}

# Quitar el DHCP de VirtualBox en gestion: ahi las IP las pone OPNsense
& $vbox dhcpserver remove --ifname "$nombre" *> $null
Write-Host "[OK] DHCP de VirtualBox desactivado en gestion."

Write-Host ""
Write-Host "Listo. Nombre del adaptador de gestion: $nombre"
Write-Host "Si una VM importada da error de red, en Configuracion -> Red -> Adaptador de gestion elige este adaptador."
