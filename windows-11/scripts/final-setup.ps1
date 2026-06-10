Write-Output "=== Verification de BitLocker ==="
Disable-BitLocker -MountPoint "C:" -ErrorAction SilentlyContinue

$status = Get-BitLockerVolume -MountPoint "C:"
while ($status.EncryptionPercentage -gt 0) {
    Write-Output "Dechiffrement en cours... $($status.EncryptionPercentage)%"
    Start-Sleep -Seconds 5
    $status = Get-BitLockerVolume -MountPoint "C:"
}
Write-Output "BitLocker desactive."

Write-Output "=== Nettoyage ==="
Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue