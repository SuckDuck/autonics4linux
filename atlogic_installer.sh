#!/bin/bash
#
# atLogic Installer Script
#
# This script installs the atLogic software for programming Autonics LP-A and LP-S PLCs
# inside a dedicated Wine environment.
#
# Notes:
# - The atLogic installer (*.exe) must be placed in the same folder as this script.
# - This script must be run as root.
# - When prompted during the installation, **select Windows XP compatibility mode**.
# - At the end of the installation, when asked whether to launch atLogic, **choose No**.
#
# DEPENDENCIES:
#   - lib32-glibc
#   - lib32-libxext
#   - winetricks
#
# Tested on Arch Linux. Package names may differ on other distributions.

WINE_TAR=PlayOnLinux-winecx-18.1.0-cx-linux-amd64.tar.gz
WINE_URL=http://www.playonlinux.com/wine/binaries/phoenicis/cx-linux-amd64/$WINE_TAR
WINE_SHA1SUM="3735e5188ea8d0bc9feec62ab1ec337b9f74f707 $WINE_TAR"
INSTALL_ROUTE="/opt/atlogic"
ARCH=win64
ATLOGIC_INSTALLER='atLogic(ENG)_v2.4.0.0 Fin.exe'
ATLOGIC_SHA1SUM="c75785dcf292ee85894f60769dd4d4c808ec0cf7  $ATLOGIC_INSTALLER"
ATLOGIC_FIX_ROUTE="$INSTALL_ROUTE/wineprefix/drive_c/Program Files (x86)/Autonics/atLogic(DevENG)"
XML_FIX_SHA1SUM="7cb3b5e919e9ea6a4c8f26b37be4340a7f2f46a0  xml_fix.zip"
BASE_ROUTE=$(pwd)
BINARIE_ROUTE="/usr/local/bin"

# VERIFY IF USER IS ROOT
if ! [ $(id -u) -eq 0 ]; then
    echo "user most be root"
    exit 1
fi

# REMOVE ATLOGIC IF IT IS ALREADY INSTALLED
if [ -d "$INSTALL_ROUTE" ]; then
    read -n 1 -sp "atLogic already seems to be installed, would you like to remove it? y/n " yn
    echo
    if ! [ $yn = y ]; then
        exit 1
    fi

    sudo rm -r $INSTALL_ROUTE
    sudo rm -f $BINARIE_ROUTE/atLogic
    echo "atLogic has been succesfully uninstalled"
    exit 0
fi

# VERIFY THE ATLOGIC INSTALLER'S SHA1SUM
echo $ATLOGIC_SHA1SUM | sha1sum -c
if ! [ $? -eq 0 ]; then
    echo "atLogic installer is invalid"
    exit 1 
fi

# VERIFY THE XML FIX FILE SHA1SUM
echo $XML_FIX_SHA1SUM | sha1sum -c
if ! [ $? -eq 0 ]; then
    echo "atLogic installer is invalid"
    exit 1 
fi

# DOWNLOAD WINE IF IT IS NOT DOWNLOADED ALREADY
if ! [ -a "$WINE_TAR" ]; then
    wget $WINE_URL
fi

# VERIFY THE WINE BINARIE'S SHA1SUM
echo $WINE_SHA1SUM | sha1sum -c
if ! [ $? -eq 0 ]; then
    echo "Wine package is invalid"
    exit 1 
fi

# CREATE ATLOGIC INSTALL ROUTE
mkdir $INSTALL_ROUTE

# EXTRACT WINE
mv $WINE_TAR $INSTALL_ROUTE
cd $INSTALL_ROUTE
tar -xf $WINE_TAR

chown -R root:root ../atlogic

# CREATE THE WINE PREFIX
export PATH=/opt/atlogic/bin:$PATH
export LD_LIBRARY_PATH=/opt/atlogic/lib:$LD_LIBRARY_PATH
export WINEPREFIX="$INSTALL_ROUTE/wineprefix"
export WINEARCH=$ARCH
wine64 wineboot

# INSTALLS MSXML3 WITH WINETRICKS
winetricks msxml3

# SET WINDOWSXP COMPATIBILITY MODE
winecfg

# INSTALLS ATLOGIC
cd $BASE_ROUTE
wine64 "$ATLOGIC_INSTALLER"

# INSTALL THE XML FIX
cp xml_fix.zip "$ATLOGIC_FIX_ROUTE"
cd "$ATLOGIC_FIX_ROUTE"
unzip -o xml_fix.zip

# REMOVE INNECESARY BS FROM WINEPREFIX
rm -r "$WINEPREFIX/drive_c/windows/Installer"
rm -r "$WINEPREFIX/drive_c/windows/system32/gecko/2.47"
rm -r "$WINEPREFIX/drive_c/windows/syswow64/gecko/2.47"

# CREATE THE EXECUTABLE
echo \
'#! /bin/bash
INSTALL_ROUTE="/opt/atlogic"
export PATH=/opt/atlogic/bin:$PATH
export LD_LIBRARY_PATH=/opt/atlogic/lib:$LD_LIBRARY_PATH
export WINEPREFIX="$INSTALL_ROUTE/wineprefix"
if [ -d "/tmp/atlogic_$USER" ]; then
    echo "atLogic is already being executed by this user"
    exit 1
fi
cp -r "$INSTALL_ROUTE/wineprefix" "/tmp/atlogic_$USER"
export WINEPREFIX="/tmp/atlogic_$USER"
wine64 "$WINEPREFIX/drive_c/Program Files (x86)/Autonics/atLogic(DevENG)/atLogic.exe"
rm -rf "/tmp/atlogic_$USER"' > $BINARIE_ROUTE/atLogic
chmod 755 $BINARIE_ROUTE/atLogic