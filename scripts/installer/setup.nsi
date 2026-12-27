Unicode true
RequestExecutionLevel user
ManifestDPIAware true
SetCompressor zlib
CRCCheck force
AllowSkipFiles off
ShowInstDetails show
ShowUninstDetails show

!include MUI2.nsh
!include x64.nsh
!include LogicLib.nsh
!include Win\COM.nsh

!define GAME "Project Face 0.4.3.exe"
!define REMOVE "Uninstall Project Face.exe"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\ProjectFace-0.4.3"
!define MENU "$SMPROGRAMS\Project Face 0.4.3.lnk"
!define DESKTOP "$DESKTOP\Project Face 0.4.3.lnk"
!define ROOT "${__FILEDIR__}\.."
Name "Project Face 0.4.3"
OutFile "${ROOT}\Project Face Setup 0.4.3 RU-EN.exe"
InstallDir "$LOCALAPPDATA\Programs\Project Face 0.4.3"
BrandingText "Project Face   /   0.4.3"
VIProductVersion 0.4.3.0
VIAddVersionKey /LANG=1033 ProductName "Project Face"
VIAddVersionKey /LANG=1033 FileDescription "Project Face 0.4.3 Setup"
VIAddVersionKey /LANG=1033 FileVersion "0.4.3.0"
VIAddVersionKey /LANG=1033 ProductVersion "0.4.3"
VIAddVersionKey /LANG=1033 LegalCopyright "Project Face contributors"

!define MUI_LANGDLL_ALLLANGUAGES
!define MUI_LANGDLL_WINDOWTITLE "Project Face 0.4.3"
!define MUI_LANGDLL_INFO "Choose a language / Выберите язык"
!define MUI_ICON "${ROOT}\icon.ico"
!define MUI_UNICON "${ROOT}\icon.ico"
!define MUI_BGCOLOR "11141D"
!define MUI_TEXTCOLOR "F3F4F8"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${__FILEDIR__}\header.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${__FILEDIR__}\panel.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${__FILEDIR__}\panel.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Project Face 0.4.3"
!define MUI_WELCOMEPAGE_TEXT "$(Intro)"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW WelcomeStyle
!insertmacro MUI_PAGE_WELCOME
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE ValidateFolder
!insertmacro MUI_PAGE_DIRECTORY
Page custom Shortcuts
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "$(Ready)"
!define MUI_FINISHPAGE_TEXT "$(Complete)"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${GAME}"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_FINISHPAGE_RUN_TEXT "$(Play)"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW FinishStyle
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Russian"

!macro Text key en ru
  LangString ${key} ${LANG_ENGLISH} "${en}"
  LangString ${key} ${LANG_RUSSIAN} "${ru}"
!macroend
!insertmacro Text Intro "Can you recreate a face from memory?$\r$\n$\r$\nChoose an installation folder, then decide where to add shortcuts. The game will be installed for your Windows account only.$\r$\n$\r$\nSelect Next to begin." "Сможете воссоздать лицо по памяти?$\r$\n$\r$\nВыберите папку для игры и укажите, где создать ярлыки. Игра будет установлена только для вашей учётной записи Windows.$\r$\n$\r$\nНажмите «Далее», чтобы начать."
!insertmacro Text Ready "Ready to play" "Игра установлена"
!insertmacro Text Complete "Project Face 0.4.3 is installed. Select Finish to close setup." "Project Face 0.4.3 установлена. Нажмите «Готово», чтобы закрыть программу установки."
!insertmacro Text Play "Launch Project Face" "Запустить Project Face"
!insertmacro Text ShortTitle "Game shortcuts" "Ярлыки игры"
!insertmacro Text ShortInfo "Choose where to launch Project Face." "Выберите, откуда запускать Project Face."
!insertmacro Text StartLink "Add to the Start menu" "Добавить ярлык в меню «Пуск»"
!insertmacro Text DeskLink "Create a desktop shortcut" "Создать ярлык на рабочем столе"
!insertmacro Text Location "Installation folder" "Папка установки"
!insertmacro Text Optional "Both shortcuts are optional. You can also start the game directly from the installation folder." "Оба ярлыка необязательны. Игру также можно запускать прямо из папки установки."
!insertmacro Text BadFolder "Choose an empty folder so existing files are not overwritten." "Выберите пустую папку, чтобы не перезаписать существующие файлы."
!insertmacro Text MoveFirst "To change folders, uninstall the existing copy of Project Face 0.4.3 first." "Чтобы сменить папку, сначала удалите установленную копию Project Face 0.4.3."
!insertmacro Text WrongOS "Project Face requires 64-bit Windows." "Для Project Face нужна 64-разрядная версия Windows."
!insertmacro Text CopyGame "Installing game files and credits…" "Установка игры и сведений об авторах…"
!insertmacro Text Register "Setting up the uninstaller…" "Настройка программы удаления…"
!insertmacro Text Configure "Updating shortcuts…" "Обновление ярлыков…"
!insertmacro Text Failed "Setup could not finish. Check folder permissions and available space." "Установка не завершена. Проверьте права на запись и свободное место."
!insertmacro Text InUse "Close Project Face and try again. Windows could not remove the game files." "Не удалось удалить файлы игры. Закройте Project Face и повторите попытку."
!insertmacro Text LinkError "Shortcut not created. Check for an existing shortcut or a protected folder:" "Ярлык не создан. Проверьте, нет ли одноимённого ярлыка или запрета записи в папку:"

Var Previous
Var StartChoice
Var DeskChoice
Var StartBox
Var DeskBox

Function un.onInit
  !insertmacro MUI_UNGETLANGUAGE
FunctionEnd

Function .onInit
  SetShellVarContext current
  !insertmacro MUI_LANGDLL_DISPLAY
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "$(WrongOS)" /SD IDOK
    Abort
  ${EndIf}
  StrCpy $StartChoice ${BST_CHECKED}
  StrCpy $DeskChoice ${BST_UNCHECKED}
  ReadRegStr $Previous HKCU "${KEY}" "InstallLocation"
  ${If} $Previous != ""
  ${AndIf} ${FileExists} "$Previous\${REMOVE}"
    StrCpy $INSTDIR $Previous
    ReadRegDWORD $StartChoice HKCU "${KEY}" "MenuShortcut"
    ReadRegDWORD $DeskChoice HKCU "${KEY}" "DesktopShortcut"
  ${Else}
    StrCpy $Previous ""
  ${EndIf}
FunctionEnd

Function WelcomeStyle
  SetCtlColors $mui.WelcomePage.Title "FFBC61" "11141D"
FunctionEnd

Function FinishStyle
  SetCtlColors $mui.FinishPage.Title "64D8C4" "11141D"
  ; The themed checkbox ignores SetCtlColors on dark backgrounds.
  System::Call 'UXTHEME::SetWindowTheme(p$mui.FinishPage.Run,w" ",w" ")'
FunctionEnd

Function ValidateFolder
  ${If} $Previous != ""
    ${If} $INSTDIR != $Previous
      MessageBox MB_ICONEXCLAMATION "$(MoveFirst)" /SD IDOK
      Abort
    ${EndIf}
  ${ElseIf} ${FileExists} "$INSTDIR\*.*"
    FindFirst $0 $1 "$INSTDIR\*.*"
    ${DoWhile} $1 != ""
      ${If} $1 != "."
      ${AndIf} $1 != ".."
        FindClose $0
        MessageBox MB_ICONEXCLAMATION "$(BadFolder)" /SD IDOK
        Abort
      ${EndIf}
      FindNext $0 $1
    ${Loop}
    FindClose $0
  ${EndIf}
FunctionEnd

Function SaveChoices
  Pop $0
  ${NSD_GetState} $StartBox $StartChoice
  ${NSD_GetState} $DeskBox $DeskChoice
FunctionEnd

Function Shortcuts
  !insertmacro MUI_HEADER_TEXT "$(ShortTitle)" "$(ShortInfo)"
  nsDialogs::Create 1018
  Pop $0
  ${If} $0 == error
    Abort
  ${EndIf}
  ${NSD_CreateLabel} 0 2u 100% 24u "$(Optional)"
  Pop $0
  ${NSD_CreateCheckbox} 4u 35u 95% 14u "$(StartLink)"
  Pop $StartBox
  ${NSD_SetState} $StartBox $StartChoice
  ${NSD_OnClick} $StartBox SaveChoices
  ${NSD_CreateCheckbox} 4u 56u 95% 14u "$(DeskLink)"
  Pop $DeskBox
  ${NSD_SetState} $DeskBox $DeskChoice
  ${NSD_OnClick} $DeskBox SaveChoices
  ${NSD_CreateGroupBox} 0 87u 100% 43u "$(Location)"
  Pop $0
  ${NSD_CreateLabel} 8u 101u 94% 24u "$INSTDIR"
  Pop $0
  nsDialogs::Show
FunctionEnd

; A shortcut may have been replaced since the last installation.
!macro CheckShortcut path value
  ReadRegDWORD $0 HKCU "${KEY}" "${value}"
  ${If} $0 == 1
  ${AndIf} ${FileExists} "${path}"
    StrCpy $0 0
    !insertmacro ComHlpr_CreateInProcInstance ${CLSID_ShellLink} ${IID_IShellLink} r1 ""
    ${If} $1 P<> 0
      ${IUnknown::QueryInterface} $1 '("${IID_IPersistFile}",.r2)'
      ${If} $2 P<> 0
        ${IPersistFile::Load} $2 '("${path}",${STGM_READ}).r3'
        ${If} $3 == 0
          ${IShellLink::GetPath} $1 '(.r4,${NSIS_MAX_STRLEN},0,4).r3'
          ${If} $3 == 0
          ${AndIf} $4 == "$INSTDIR\${GAME}"
            StrCpy $0 1
          ${EndIf}
        ${EndIf}
        ${IUnknown::Release} $2 ""
      ${EndIf}
      ${IUnknown::Release} $1 ""
    ${EndIf}
  ${EndIf}
!macroend

!macro Shortcut path value choice
  !insertmacro CheckShortcut "${path}" "${value}"
  ${If} ${choice} == ${BST_CHECKED}
    ClearErrors
    ${If} ${FileExists} "${path}"
    ${AndIf} $0 != 1
      SetErrors
    ${Else}
      CreateShortcut "${path}" "$INSTDIR\${GAME}" "" "$INSTDIR\icon.ico" 0
    ${EndIf}
    ${If} ${Errors}
      MessageBox MB_ICONEXCLAMATION "$(LinkError)$\r$\n${path}" /SD IDOK
    ${Else}
      WriteRegDWORD HKCU "${KEY}" "${value}" 1
    ${EndIf}
  ${Else}
    ${If} $0 == 1
      Delete "${path}"
    ${EndIf}
    WriteRegDWORD HKCU "${KEY}" "${value}" 0
  ${EndIf}
!macroend

Section "Project Face"
  Call ValidateFolder
  DetailPrint "$(CopyGame)"
  ClearErrors
  SetOutPath "$INSTDIR"
  ${If} ${Errors}
    MessageBox MB_ICONSTOP "$(Failed)" /SD IDOK
    Abort
  ${EndIf}
  File "${ROOT}\${GAME}"
  File "${ROOT}\icon.ico"
  File "${ROOT}\PHOTO_CREDITS.txt"
  File "${ROOT}\THIRD_PARTY.txt"
  DetailPrint "$(Register)"
  WriteUninstaller "$INSTDIR\${REMOVE}"
  WriteRegStr HKCU "${KEY}" "DisplayName" "Project Face 0.4.3"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "0.4.3"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" '"$INSTDIR\icon.ico"'
  WriteRegStr HKCU "${KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\${REMOVE}"'
  WriteRegDWORD HKCU "${KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
  ${If} ${Errors}
    MessageBox MB_ICONSTOP "$(Failed)" /SD IDOK
    Abort
  ${EndIf}
  DetailPrint "$(Configure)"
  !insertmacro Shortcut "${MENU}" MenuShortcut $StartChoice
  !insertmacro Shortcut "${DESKTOP}" DesktopShortcut $DeskChoice
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  ${If} $0 != $INSTDIR
    Abort
  ${EndIf}
  ; Windows can briefly keep the executable mapped after the game exits.
  StrCpy $1 10
  ${Do}
    ClearErrors
    Delete "$INSTDIR\${GAME}"
    ${IfNot} ${Errors}
      ${ExitDo}
    ${EndIf}
    IntOp $1 $1 - 1
    ${If} $1 == 0
      MessageBox MB_ICONSTOP "$(InUse)" /SD IDOK
      Abort
    ${EndIf}
    Sleep 250
  ${Loop}
  ClearErrors
  Delete "$INSTDIR\icon.ico"
  Delete "$INSTDIR\PHOTO_CREDITS.txt"
  Delete "$INSTDIR\THIRD_PARTY.txt"
  ${If} ${Errors}
    MessageBox MB_ICONSTOP "$(InUse)" /SD IDOK
    Abort
  ${EndIf}
  !insertmacro CheckShortcut "${MENU}" MenuShortcut
  ${If} $0 == 1
    Delete "${MENU}"
  ${EndIf}
  !insertmacro CheckShortcut "${DESKTOP}" DesktopShortcut
  ${If} $0 == 1
    Delete "${DESKTOP}"
  ${EndIf}
  DeleteRegKey HKCU "${KEY}"
  Delete "$INSTDIR\${REMOVE}"
  RMDir "$INSTDIR"
SectionEnd
