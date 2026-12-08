<img width="600" height="296" alt="mac" src="https://github.com/user-attachments/assets/eb238422-54f4-42f3-a321-0ba2277b5ab6" />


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
