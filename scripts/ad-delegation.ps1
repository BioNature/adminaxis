<#
.SYNOPSIS
  Nadaje kontu serwisowemu AdminAxis prawa do zarządzania kontami w gałęzi
  startowej Active Directory (i tylko w niej).

.DESCRIPTION
  Bez tego skryptu AdminAxis tylko czyta katalog. Po nim konto serwisowe może
  w gałęzi startowej (i jej jednostkach OU):
    - zakładać i usuwać konta użytkowników,
    - zmieniać ich dane (imię, nazwisko, e-mail, telefon, stanowisko…),
      włączać i wyłączać konta, odblokowywać je,
    - resetować hasła (hasło tymczasowe),
    - zmieniać członkostwo w grupach leżących w gałęzi (role AA…).
  Poza gałęzią startową nie dostaje niczego. Konta chronione przez AD
  (administratorzy domeny itp., adminCount=1) i tak są poza jego zasięgiem,
  a AdminAxis dodatkowo ich nie zmienia.

  Skrypt zakłada też w gałęzi grupy ról, których jeszcze nie ma (domyślnie
  AAAdmin i AAUser – rola samoobsługi, którą dostają nowe konta).

  Uruchom na kontrolerze domeny jako administrator domeny. Ponowne
  uruchomienie niczego nie psuje. -Remove odbiera nadane prawa.

.EXAMPLE
  .\ad-delegation.ps1 -BaseDN "OU=Biuro,DC=firma,DC=lan" -ServiceAccount svc-adminaxis

.EXAMPLE
  .\ad-delegation.ps1 -BaseDN "OU=Biuro,DC=firma,DC=lan" -ServiceAccount svc-adminaxis -GroupsOU "OU=Grupy,OU=Biuro,DC=firma,DC=lan"

.EXAMPLE
  .\ad-delegation.ps1 -BaseDN "OU=Biuro,DC=firma,DC=lan" -ServiceAccount svc-adminaxis -Remove
#>
[CmdletBinding()]
param(
    # Gałąź startowa AdminAxis (ta sama co w: directory-services setup --base).
    [Parameter(Mandatory)] [string] $BaseDN,
    # Login (sAMAccountName) konta serwisowego.
    [Parameter(Mandatory)] [string] $ServiceAccount,
    # Gdzie założyć brakujące grupy ról (domyślnie: gałąź startowa).
    [string] $GroupsOU = $BaseDN,
    # Grupy ról do założenia, jeśli ich nie ma.
    [string[]] $Groups = @('AAAdmin', 'AAUser'),
    # Odbiera prawa nadane wcześniej temu kontu w gałęzi (grup nie usuwa).
    [switch] $Remove
)

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

try { $null = Get-ADOrganizationalUnit -Identity $BaseDN }
catch { throw "Nie ma jednostki (OU) $BaseDN – sprawdź -BaseDN." }

$svc = Get-ADUser -Identity $ServiceAccount -Properties adminCount
if ($svc.adminCount -eq 1) {
    throw "Konto $ServiceAccount jest kontem chronionym (np. w grupie administratorów). Użyj zwykłego konta – wystarczą mu prawa z tego skryptu."
}
$netbios = (Get-ADDomain).NetBIOSName
$who = "$netbios\$ServiceAccount"

function Invoke-Dsacls([string[]] $dsArgs) {
    $out = & dsacls.exe @dsArgs 2>&1
    if ($LASTEXITCODE -ne 0) { throw "dsacls $($dsArgs -join ' ') nie powiódł się:`n$out" }
}

if ($Remove) {
    Invoke-Dsacls @($BaseDN, '/R', $who)
    Write-Host "Odebrano prawa konta $who w $BaseDN. AdminAxis znowu tylko czyta katalog."
    return
}

# /I:T – ta jednostka i wszystko pod nią; /I:S – tylko obiekty pod nią.
$grants = @(
    @{ I = '/I:T'; G = "${who}:CCDC;user";             What = 'zakładanie i usuwanie kont' },
    @{ I = '/I:S'; G = "${who}:RPWP;;user";            What = 'zmiana danych, włączanie, wyłączanie i odblokowanie kont' },
    @{ I = '/I:S'; G = "${who}:CA;Reset Password;user"; What = 'reset hasła' },
    @{ I = '/I:S'; G = "${who}:RPWP;member;group";      What = 'członkostwo w grupach gałęzi (role AA…)' }
)
foreach ($g in $grants) {
    Invoke-Dsacls @($BaseDN, $g.I, '/G', $g.G)
    Write-Host "  [x] $($g.What)"
}

foreach ($name in $Groups) {
    $found = Get-ADGroup -LDAPFilter "(sAMAccountName=$name)" -SearchBase $BaseDN
    if ($found) { Write-Host "  [=] grupa $name już jest"; continue }
    if (Get-ADGroup -LDAPFilter "(sAMAccountName=$name)") {
        Write-Warning "Grupa $name istnieje poza gałęzią startową – AdminAxis jej nie widzi. Przenieś ją do $GroupsOU albo usuń i uruchom skrypt ponownie."
        continue
    }
    New-ADGroup -Name $name -SamAccountName $name -GroupScope Global -GroupCategory Security `
        -Path $GroupsOU -Description 'Rola AdminAxis'
    Write-Host "  [+] założono grupę $name w $GroupsOU"
}

Write-Host ""
Write-Host "Gotowe. Konto $who może zarządzać kontami w $BaseDN."
Write-Host "Sprawdź w AdminAxis: directory-services status (Zapis kont: tak)."
