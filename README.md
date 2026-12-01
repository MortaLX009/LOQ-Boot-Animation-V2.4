LOQ Boot Animation V2.4

Bring the Lenovo LOQ-style boot animation to your Windows PC, with an added sound effect!

We have all been fascinated by the sleek boot animation featured on Lenovo LOQ gaming PCs. This project aims to bring a similar experience to your Windows computer.

With this project, you can install the animation using a simple setup script and control it through a dedicated Configurer.

✨ Features

- LOQ-style boot animation: Enjoy a gaming-inspired startup experience.
- Added sound: The animation comes with an accompanying sound effect.
- Easy installation: A batch-file installer handles the installation.
- Dedicated Configurer: Enable or disable the animation whenever you want.
- Built-in Checker: Check installation files and the current animation status.
- Uninstaller: Remove the installation and its associated configuration.

💻 Requirements

- Windows 10 or later.
- Administrator permission for installation.
- The downloaded release package.

📦 Installation

1. Visit the "Releases" (https://github.com/MortaLX009/LOQ-Boot-Animation-V2.4/releases) section.
2. Download the latest release ZIP.
3. Extract the downloaded ZIP.
4. Run "Setup.bat".
5. Allow administrator permission when prompted.
6. Follow the setup instructions.

After installation, a desktop shortcut named Configure LOQ will be created.

(Manual Installation /Risky, not for normal users/)

If u have any issues like the directory not available or you want to just simply install it in other directory(this feature is coming in the next version, V3.0) so you must follow these steps:-

1 Download the Zip from the Releases

2.instead of going into Setup.bat open it with notepad and dig via the code at the top area and find the Zip password.

3.With the password, use 7zip to unpack and extract the Actual password protected Zip inside of the root folder beside setup.bat and place it to a folder of your choice.

4.Open your Registry Editor and nagivate to HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon

5.Add a String named exactly, "Shell" , and then inside turn the value to 1 and add the path to the silentboot.vbs script within double quotes. and save.

And on the next login you will get your LOQ animation setup.
NOTE-This step doesn't produce a Configure LOQ.bat therefore you must do the uninstall and check by yourself.


⚙️ Enabling the Animation

The animation is NOT enabled automatically during installation.

To enable it:

1. Open the "Configure LOQ" shortcut on your desktop.
2. Select the Enable option.
3. The animation will be configured for your next sign-in.

You can use the same Configurer to disable the animation whenever you want.

🛠️ Configurer Options

The Configurer provides the following options:

Option| Description
Enable / Disable| Control the LOQ boot animation
Checker| Check installation files and status
Uninstaller| Remove the complete installation
Exit| Close the Configurer

🗑️ Uninstallation

1. Open the Configure LOQ desktop shortcut.
2. Select the Uninstaller option.
3. Confirm the uninstall operation.
4. The Configurer will close and the cleanup process will remove the installation files and shortcut.

⚠️ Important Notes

- The animation is not enabled automatically by Setup.
- Use the Configurer to enable or disable it.
- Do not manually delete installation files while the animation is enabled.
- This project is intended for Windows 10 and later.
- This is an independent community project and is not an official Lenovo product.

🐛 Feedback and Contributions

This is my first public GitHub repository!

I'm still learning, and I happily welcome suggestions, bug reports, improvements and contributions.

If you encounter an issue or have an idea, feel free to open an issue in this repository.

You can also reach me through email:

mortalx009x@proton.me

📜 License

This project is licensed under the GNU Affero General Public License v3.0 (AGPL-3.0).

See the "LICENSE" (LICENSE) file for details.

---

Made by MortaLX009

Thanks for checking out my project. Hope you enjoy it!