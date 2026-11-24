# conectar-vms.ps1 - Munio AAI
# Conecta cada maquina del laboratorio a su red. Ejecutar DESPUES de crear-redes.ps1,
# con todas las VM APAGADAS. Las maquinas que aun no existan se saltan sin error.
# Uso: PowerShell como administrador ->  .\conectar-vms.ps1

$vbox = Join-Path $env:ProgramFiles "Oracle\VirtualBox\VBoxManage.exe"
if (-not (Test-Path $vbox)) { throw "No encuentro VBoxManage en $vbox." }

# Nombres de las VM (cambialos aqui si en VirtualBox se llaman distinto)
$VM_OPNSENSE   = "OPNsense"
$VM_SRV        = "munio-srv"
$VM_KALI       = "Kali"
$VM_CONFIANZA  = "alpine-confianza"
$VM_IOT        = "alpine-iot"
$VM_CAM        = "alpine-cam"
$VM_TRUNK      = "alpine-trunk"

# Adaptador de gestion: el solo anfitrion que tiene 10.10.10.2 (lo crea crear-redes.ps1)
$hostonly = & $vbox list hostonlyifs | Out-String
$bloque = ($hostonly -split "(\r?\n){2,}") | Where-Object { $_ -match "IPAddress:\s+10\.10\.10\.2\b" } | Select-Object -First 1
if (-not $bloque) { throw "No hay adaptador solo anfitrion con 10.10.10.2. Ejecuta antes crear-redes.ps1." }
$GESTION = ([regex]::Match($bloque, "Name:\s+(.+)")).Groups[1].Value.Trim()
Write-Host "Adaptador de gestion: $GESTION"

$vms = & $vbox list vms | Out-String
function Existe($nombre) { return $vms -match ('"' + [regex]::Escape($nombre) + '"') }

function Conectar($vm, $nic, $tipo, $red, $promisc = "deny") {
    if (-not (Existe $vm)) { Write-Host "[--] $vm no existe todavia, se salta."; return }
    $args = @("modifyvm", $vm, "--nic$nic", $tipo, "--nictype$nic", "82540EM",
              "--cableconnected$nic", "on", "--nicpromisc$nic", $promisc)
    switch ($tipo) {
        "natnetwork" { $args += @("--nat-network$nic", $red) }
        "hostonly"   { $args += @("--hostonlyadapter$nic", $red) }
        "intnet"     { $args += @("--intnet$nic", $red) }
    }
    & $vbox @args
    if ($LASTEXITCODE -eq 0) { Write-Host "[OK] $vm tarjeta $nic -> $red" }
    else { Write-Host "[!!] Error en $vm tarjeta $nic (la VM esta encendida?)" }
}

# OPNsense: em0..em6, en este orden exacto
Conectar $VM_OPNSENSE 1 "natnetwork" "munio-wan"          # em0 WAN
Conectar $VM_OPNSENSE 2 "hostonly"   $GESTION             # em1 gestion 10.10.10.1
Conectar $VM_OPNSENSE 3 "intnet"     "munio-confianza"    # em2
Conectar $VM_OPNSENSE 4 "intnet"     "munio-iot"          # em3
Conectar $VM_OPNSENSE 5 "intnet"     "munio-camaras"      # em4
Conectar $VM_OPNSENSE 6 "intnet"     "munio-invitados"    # em5
Conectar $VM_OPNSENSE 7 "intnet"     "munio-trunk" "allow-all"   # em6 prueba 802.1Q

# Servidor en gestion (10.10.10.10), nunca en confianza
Conectar $VM_SRV 1 "hostonly" $GESTION

# Kali empieza en la WAN (atacante externo); se cambia a mano a munio-invitados para el ataque interno
Conectar $VM_KALI 1 "natnetwork" "munio-wan"

# Maquinas de cada zona
Conectar $VM_CONFIANZA 1 "intnet" "munio-confianza"
Conectar $VM_IOT       1 "intnet" "munio-iot"
Conectar $VM_CAM       1 "intnet" "munio-camaras"
Conectar $VM_TRUNK     1 "intnet" "munio-trunk" "allow-all"

Write-Host ""
Write-Host "Hecho. Comprueba OPNsense con:"
Write-Host "  & `"$vbox`" showvminfo `"$VM_OPNSENSE`" --machinereadable | findstr /i `"nic hostonly intnet natnet`""
