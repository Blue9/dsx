Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public struct XIGamepad { public ushort wButtons; public byte bLeftTrigger; public byte bRightTrigger; public short sThumbLX; public short sThumbLY; public short sThumbRX; public short sThumbRY; }
public struct XIState { public uint dwPacketNumber; public XIGamepad Gamepad; }
public class XIG { [DllImport("xinput1_4.dll")] public static extern uint XInputGetState(uint idx, ref XIState s); }
"@
$state = New-Object XIState
$connected = @()
for ($i = 0; $i -lt 4; $i++) { if ([XIG]::XInputGetState($i, [ref]$state) -eq 0) { $connected += $i } }
if ($connected.Count -eq 0) { Write-Output "no XInput controller found - is dsx running?"; exit 1 }
Write-Output ("connected slots: " + ($connected -join ", ") + " - polling all for 30 seconds")
$seen = @{}; $packets = @{}
foreach ($s in $connected) { $seen[$s] = @{}; $packets[$s] = @{} }
$deadline = (Get-Date).AddSeconds(30)
while ((Get-Date) -lt $deadline) {
  foreach ($s in $connected) {
    if ([XIG]::XInputGetState($s, [ref]$state) -eq 0) {
      $seen[$s][[int]$state.Gamepad.bRightTrigger] = 1
      $packets[$s][$state.dwPacketNumber] = 1
    }
  }
  Start-Sleep -Milliseconds 30
}
foreach ($s in $connected) {
  Write-Output ("slot " + $s + ": distinct RT values=" + $seen[$s].Count + ", packet changes=" + $packets[$s].Count)
}
