# autonics4linux

A collection of scripts to help install various Autonics software using `Wine` on GNU/Linux.  

## Currently supported software:
* [atLogic](#atlogic)

## atLogic
This script installs the atLogic software for programming Autonics LP-A and LP-S PLCs
inside a dedicated Wine environment.

### Requirements:
* 32 bits `glibc`
* 32 bits `libxext`
* `winetricks`

### Instructions:

1. Clone this repository:
1. Download the atLogic 2.4.0 installer from the Autonics [website](https://www.autonics.com/us/service/data/view/9/24286).
1. Extract the installer contents into the root of this repository (same folder as the script).
1. Run the installer script:
    ```bash
    sudo ./atLogic_installer.sh
1. When prompted, select the **Windows XP** compatibility mode.  
![compatibilty_mode](media/winecfg.png).
1. Follow the installer.
1. When prompted, de-select `Run atLogic 2.4.0.0`.  
![finish_install](media/finish_install.png)  
1. Run atlogic with the `atLogic` script located on `/usr/local/bin/`.
1. To uninstall, run the installer script again.

### Troubleshooting

- **Problem:** Issues saving files within atLogic.  
  **Solution:**  Ensure you selected **Windows XP compatibility mode** when running the installer script.