; The installer of Windows. It works for the user who runs it, so it asks for no administrator.
; make_installer.sh gives PROGRAM, VERSION, NUMBERS, ROOT, ART, NOTICES and OUT.
Unicode true
ManifestDPIAware true
SetCompressor /SOLID lzma
RequestExecutionLevel user
Name "Apheresis"
OutFile "${OUT}"
InstallDir "$LOCALAPPDATA\Programs\Apheresis"
InstallDirRegKey HKCU "Software\Apheresis" "Folder"
BrandingText "Apheresis ${VERSION}"

!include MUI2.nsh
!include FileFunc.nsh
!include x64.nsh
!include WinVer.nsh

!define LISTED "Software\Microsoft\Windows\CurrentVersion\Uninstall\Apheresis"
!define MUI_ICON "${ROOT}/native/icon/apheresis.ico"
!define MUI_UNICON "${ROOT}/native/icon/apheresis.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${ART}/side.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${ART}/side.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "$(ABOUT)"
!define MUI_COMPONENTSPAGE_NODESC
!define MUI_FINISHPAGE_RUN "$INSTDIR\apheresis.exe"
!define MUI_UNCONFIRMPAGE_TEXT_TOP "$(KEEPS)"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${ROOT}/LICENSE.md"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

LangString ABOUT ${LANG_ENGLISH} "Apheresis reviews, rates and groups your photos.$\r$\n$\r$\nIt is installed only for you, without an administrator. Your photos are not touched.$\r$\n$\r$\nClick Next to continue."
LangString ABOUT ${LANG_SPANISH} "Apheresis revisa, puntúa y agrupa tus fotos.$\r$\n$\r$\nSe instala solo para ti, sin administrador. Tus fotos no se tocan.$\r$\n$\r$\nPulsa Siguiente para continuar."
LangString KEEPS ${LANG_ENGLISH} "Apheresis will be removed. Your photos, albums and settings stay."
LangString KEEPS ${LANG_SPANISH} "Se quitará Apheresis. Tus fotos, álbumes y ajustes se quedan."
LangString PROGRAM_NAME ${LANG_ENGLISH} "Apheresis"
LangString PROGRAM_NAME ${LANG_SPANISH} "Apheresis"
LangString DESKTOP_NAME ${LANG_ENGLISH} "Shortcut on the desktop"
LangString DESKTOP_NAME ${LANG_SPANISH} "Acceso directo en el escritorio"
LangString TOO_OLD ${LANG_ENGLISH} "Apheresis needs Windows 10 or later, of 64 bits."
LangString TOO_OLD ${LANG_SPANISH} "Apheresis necesita Windows 10 o posterior, de 64 bits."
LangString IS_OPEN ${LANG_ENGLISH} "Close Apheresis to continue."
LangString IS_OPEN ${LANG_SPANISH} "Cierra Apheresis para continuar."

VIProductVersion "${NUMBERS}.0"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductName" "Apheresis"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileDescription" "Apheresis installer"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "LegalCopyright" "CodedSpirit-dev"

; Waits until the program is closed: Windows does not let anybody write on an open one.
!macro WAIT_CLOSED
    ${Do}
        ${IfNot} ${FileExists} "$INSTDIR\apheresis.exe"
            ${Break}
        ${EndIf}
        ClearErrors
        FileOpen $0 "$INSTDIR\apheresis.exe" a
        ${IfNot} ${Errors}
            FileClose $0
            ${Break}
        ${EndIf}
        MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(IS_OPEN)" /SD IDCANCEL IDRETRY +2
        Abort
    ${Loop}
!macroend

Function .onInit
    ${IfNot} ${RunningX64}
    ${OrIfNot} ${AtLeastWin10}
        MessageBox MB_ICONSTOP "$(TOO_OLD)" /SD IDOK
        Abort
    ${EndIf}
FunctionEnd

Section "$(PROGRAM_NAME)"
    SectionIn RO
    !insertmacro WAIT_CLOSED
    SetOutPath "$INSTDIR"
    File "/oname=apheresis.exe" "${PROGRAM}"
    File "${ROOT}/native/icon/apheresis.ico"
    File "${ROOT}/LICENSE.md"
    File "${ROOT}/NOTICE"
    File "/oname=THIRD-PARTY-NOTICES.txt" "${NOTICES}"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    CreateShortcut "$SMPROGRAMS\Apheresis.lnk" "$INSTDIR\apheresis.exe" "" "$INSTDIR\apheresis.ico"
    WriteRegStr HKCU "Software\Apheresis" "Folder" "$INSTDIR"
    WriteRegStr HKCU "${LISTED}" "DisplayName" "Apheresis"
    WriteRegStr HKCU "${LISTED}" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "${LISTED}" "DisplayIcon" "$INSTDIR\apheresis.ico"
    WriteRegStr HKCU "${LISTED}" "Publisher" "CodedSpirit-dev"
    WriteRegStr HKCU "${LISTED}" "URLInfoAbout" "https://github.com/CodedSpirit-dev/apheresis"
    WriteRegStr HKCU "${LISTED}" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKCU "${LISTED}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
    WriteRegDWORD HKCU "${LISTED}" "NoModify" 1
    WriteRegDWORD HKCU "${LISTED}" "NoRepair" 1
    ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
    WriteRegDWORD HKCU "${LISTED}" "EstimatedSize" $0
SectionEnd

Section "$(DESKTOP_NAME)"
    CreateShortcut "$DESKTOP\Apheresis.lnk" "$INSTDIR\apheresis.exe" "" "$INSTDIR\apheresis.ico"
SectionEnd

; Only what the installer made: the folder can have files of the user.
Section "Uninstall"
    !insertmacro WAIT_CLOSED
    Delete "$INSTDIR\apheresis.exe"
    Delete "$INSTDIR\apheresis.ico"
    Delete "$INSTDIR\LICENSE.md"
    Delete "$INSTDIR\NOTICE"
    Delete "$INSTDIR\THIRD-PARTY-NOTICES.txt"
    Delete "$INSTDIR\uninstall.exe"
    RMDir "$INSTDIR"
    Delete "$SMPROGRAMS\Apheresis.lnk"
    Delete "$DESKTOP\Apheresis.lnk"
    DeleteRegKey HKCU "${LISTED}"
    DeleteRegKey HKCU "Software\Apheresis"
SectionEnd
