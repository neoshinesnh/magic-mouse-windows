<img width="300" height="148" alt="mac" src="https://github.com/user-attachments/assets/487e0627-43d7-477a-9bdc-2a81d9bbcdc9" />![Upload<svg font-family="-apple-system-body, ui-sans-serif, -apple-system, system-ui, &quot;Segoe UI&quot;, Helvetica, &quot;Apple Color Emoji&quot;, Arial, sans-serif, &quot;Segoe UI Emoji&quot;, &quot;Segoe UI Symbol&quot;" font-weight="400" data-d-component="svg" fill="currentColor" style="color:rgb(13, 13, 13)" viewBox="0 0 340 168" width="100%" xmlns="http://www.w3.org/2000/svg"><rect width="340" height="168" rx="8" fill="#0d1117"/><rect x="17" y="17" width="306" height="134" rx="5" stroke="#30363d" fill="none"/><text x="31" y="40" fill="#8b949e" font-size="10" letter-spacing="2">OPEN SOURCE PROJECT</text><text x="30" y="65" fill="#f0f6fc" font-size="22" font-weight="bold">Magic Mouse</text><text x="30" y="89" fill="#f0f6fc" font-size="22" font-weight="bold">for Windows</text><text x="31" y="108" fill="#8b949e" font-size="10">Enable scrolling. Simply.</text><rect x="31" y="120" width="57" height="15" rx="3" fill="#1f6feb"/><text x="59" y="130.5" fill="white" font-size="8" text-anchor="middle">PowerShell</text><rect x="94" y="120" width="58" height="15" rx="3" fill="#238636"/><text x="123" y="130.5" fill="white" font-size="8" text-anchor="middle">Windows 11</text><rect x="237" y="33" width="61" height="101" rx="30" fill="#e6edf3" stroke="#8b949e"/><path d="M237 75 Q267 65 298 75" fill="none" stroke="#8b949e" stroke-width="0.8"/><path d="M267 48 L267 66 M262 53 L267 48 L272 53 M262 61 L267 66 L272 61" stroke="#57606a" stroke-width="1.5" fill="none"/></svg>ing mac.svg…]()

# Magic Mouse for Windows

Experimental PowerShell installer for the Apple Bluetooth Magic Mouse with hardware PID 0269 on Windows 11 x64. Downloads the Apple Boot Camp package 061-62383 directly from Apple; does not redistribute drivers.

## Motivation

I created this project because my USB-C Magic Mouse worked on Windows 11, but scrolling did not. The goal is to make enabling scrolling as simple as possible without installing the full Boot Camp suite.

## Usage

Pair the mouse over Bluetooth. Install the latest 7-Zip from https://www.7-zip.org/ (minimum baseline 26.06). Review the script, open a non-administrator PowerShell window in the project directory, and run:

```powershell
Set-ExecutionPolicy -Scope Process RemoteSigned
Unblock-File -LiteralPath .\Install-MagicMouse.ps1
.\Install-MagicMouse.ps1
```

Unblock only after reviewing the file. If you have an independently trusted SHA-256 for the Apple package, pass `-ExpectedSHA256 HASH`. Approve the UAC prompt to install the driver. Test scrolling after installation.

## Security and limitations

HTTPS only, fixed Apple URL, no redirects, unique temporary directory, no automatic third-party software installation, catalog signature check, hardware ID check, native Windows driver package verification, no disabling security features. The signed catalog is checked before elevation; Windows validates the driver package when importing it. The optional hash is not a substitute for a trusted expected digest. The script is not a sandbox and does not defend against all local tampering or archive parser vulnerabilities. The driver is from 2019 and has not been audited for vulnerabilities. The fixed Apple URL may stop working. Automated installation, uninstallation, and reinstallation were successfully tested on one Windows 11 x64 machine with a USB-C Magic Mouse paired via Bluetooth. Other hardware is not supported by this release.

## Uninstall

From the project directory, run:

```powershell
.\Install-MagicMouse.ps1 -Uninstall
```

Approve the Windows UAC prompt. The script automatically finds and removes all Apple Wireless Mouse driver packages by their original INF name and provider, regardless of the Windows-assigned OEM number. No download or 7-Zip is required for removal. Keep another mouse or touchpad available, as scrolling may stop working.

If script execution is blocked, follow the PowerShell setup in Usage first.

## Troubleshooting

After installation or uninstallation, you may need to remove the Magic Mouse from **Settings > Bluetooth & devices > Devices** and pair it again. Restart Windows if necessary.

## Credits

Inspired by the Brigadier workflow: https://github.com/timsutton/brigadier . Apple drivers remain subject to their original terms. This project is unofficial and is not affiliated with Apple or Microsoft.
