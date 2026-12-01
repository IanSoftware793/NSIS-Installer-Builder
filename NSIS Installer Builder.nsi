
; ============================================================
; NSIS INSTALLER BUILDER
; Actual Installer Creation Application
; ============================================================

Unicode True

!include "MUI2.nsh"
!include "nsDialogs.nsh"
!include "LogicLib.nsh"

Name "NSIS Installer Builder"
Caption "NSIS Installer Builder"
OutFile "NSISInstallerBuilder.exe"
BrandingText "© 2026 Ian Software. All rights reversed. Since 2016."
RequestExecutionLevel user

; ============================================================
; APPLICATION VARIABLES
; ============================================================

Var AppName
Var AppVersion
Var Publisher
Var Website
Var Description

Var SourceDirectory
Var OutputExe
Var InstallDirectory
Var MainExe
Var CompilerPath
Var ProjectScript

Var AdminRequired
Var CreateShortcut

Var hAppName
Var hVersion
Var hPublisher
Var hWebsite
Var hDescription

Var hSource
Var hOutput
Var hInstall
Var hMainExe
Var hCompiler

Var hBrowseSource
Var hBrowseOutput
Var hBrowseCompiler
Var hBuild
Var hStatus

; ============================================================
; INITIALIZATION
; ============================================================

Function .onInit

    StrCpy $AppName "My Application"
    StrCpy $AppVersion "1.0.0"
    StrCpy $Publisher "My Company"

    StrCpy $SourceDirectory ""
    StrCpy $OutputExe "$EXEDIR\MyApplicationSetup.exe"
    StrCpy $InstallDirectory "$PROGRAMFILES\My Application"
    StrCpy $MainExe ""

    StrCpy $CompilerPath "${NSISDIR}\makensis.exe"
    StrCpy $ProjectScript "$EXEDIR\NSISInstallerBuilder_Project.nsi"

    StrCpy $AdminRequired 0
    StrCpy $CreateShortcut 1

    IfFileExists "$CompilerPath" compiler_found
    StrCpy $CompilerPath "$PROGRAMFILES\NSIS\makensis.exe"

    IfFileExists "$CompilerPath" compiler_found
    StrCpy $CompilerPath "$PROGRAMFILES64\NSIS\makensis.exe"

compiler_found:

FunctionEnd

; ============================================================
; WIZARD CONFIGURATION
; ============================================================

!define MUI_ABORTWARNING

!define MUI_WELCOMEPAGE_TITLE "NSIS Installer Builder"
!define MUI_WELCOMEPAGE_TEXT "Welcome to NSIS Installer Builder.$\r$\n$\r$\nCreate professional Windows installation packages using the Nullsoft Scriptable Install System.$\r$\n$\r$\nClick Next to create a new installer project."

!insertmacro MUI_PAGE_WELCOME

; ============================================================
; STEP 1 - APPLICATION INFORMATION
; ============================================================

Page custom AppPage AppLeave

Function AppPage

    nsDialogs::Create 1018
    Pop $0

    ${If} $0 == error
        Abort
    ${EndIf}

    ${NSD_CreateLabel} 0 0 280u 18u "Application Information"
    Pop $1

    ${NSD_CreateLabel} 0 28u 280u 12u "Application name:"
    Pop $1

    ${NSD_CreateText} 0 43u 280u 20u "$AppName"
    Pop $hAppName

    ${NSD_CreateLabel} 0 70u 280u 12u "Version:"
    Pop $1

    ${NSD_CreateText} 0 85u 280u 20u "$AppVersion"
    Pop $hVersion

    ${NSD_CreateLabel} 0 112u 280u 12u "Publisher:"
    Pop $1

    ${NSD_CreateText} 0 127u 280u 20u "$Publisher"
    Pop $hPublisher

    ${NSD_CreateLabel} 0 154u 280u 12u "Website:"
    Pop $1

    ${NSD_CreateText} 0 169u 280u 20u "$Website"
    Pop $hWebsite

    ${NSD_CreateLabel} 0 196u 280u 12u "Description:"
    Pop $1

    ${NSD_CreateText} 0 211u 280u 20u "$Description"
    Pop $hDescription

    nsDialogs::Show

FunctionEnd

Function AppLeave

    ${NSD_GetText} $hAppName $AppName
    ${NSD_GetText} $hVersion $AppVersion
    ${NSD_GetText} $hPublisher $Publisher
    ${NSD_GetText} $hWebsite $Website
    ${NSD_GetText} $hDescription $Description

    ${If} $AppName == ""
        MessageBox MB_ICONEXCLAMATION "Enter an application name."
        Abort
    ${EndIf}

FunctionEnd

; ============================================================
; STEP 2 - SOURCE FILES AND OUTPUT
; ============================================================

Page custom FilesPage FilesLeave

Function FilesPage

    nsDialogs::Create 1018
    Pop $0

    ${If} $0 == error
        Abort
    ${EndIf}

    ${NSD_CreateLabel} 0 0 280u 18u "Source Files and Output"
    Pop $1

    ${NSD_CreateLabel} 0 32u 280u 14u "Application source folder:"
    Pop $1

    ${NSD_CreateText} 0 49u 220u 20u "$SourceDirectory"
    Pop $hSource

    ${NSD_CreateBrowseButton} 225u 49u 55u 20u "Browse..."
    Pop $hBrowseSource

    ${NSD_OnClick} $hBrowseSource BrowseSource

    ${NSD_CreateLabel} 0 85u 280u 14u "Output installer filename:"
    Pop $1

    ${NSD_CreateText} 0 102u 220u 20u "$OutputExe"
    Pop $hOutput

    ${NSD_CreateBrowseButton} 225u 102u 55u 20u "Browse..."
    Pop $hBrowseOutput

    ${NSD_OnClick} $hBrowseOutput BrowseOutput

    ${NSD_CreateLabel} 0 143u 280u 35u "Select the folder containing your application files. All files and subfolders will be included in the installer."
    Pop $1

    nsDialogs::Show

FunctionEnd

Function BrowseSource

    nsDialogs::SelectFolderDialog "Select application source folder" "$SourceDirectory"
    Pop $0

    ${If} $0 != error
        ${NSD_SetText} $hSource $0
    ${EndIf}

FunctionEnd

Function BrowseOutput

    nsDialogs::SelectFileDialog save "$OutputExe" "Windows executable (*.exe)|*.exe|All files (*.*)|*.*"
    Pop $0

    ${If} $0 != ""
        ${NSD_SetText} $hOutput $0
    ${EndIf}

FunctionEnd

Function FilesLeave

    ${NSD_GetText} $hSource $SourceDirectory
    ${NSD_GetText} $hOutput $OutputExe

    ${If} $SourceDirectory == ""
        MessageBox MB_ICONEXCLAMATION "Select an application source folder."
        Abort
    ${EndIf}

    IfFileExists "$SourceDirectory\*.*" source_valid
        MessageBox MB_ICONEXCLAMATION "The source folder does not exist or contains no files."
        Abort

    source_valid:

    ${If} $OutputExe == ""
        MessageBox MB_ICONEXCLAMATION "Enter an output installer filename."
        Abort
    ${EndIf}

FunctionEnd

; ============================================================
; STEP 3 - INSTALLER OPTIONS
; ============================================================

Page custom OptionsPage OptionsLeave

Function OptionsPage

    nsDialogs::Create 1018
    Pop $0

    ${If} $0 == error
        Abort
    ${EndIf}

    ${NSD_CreateLabel} 0 0 280u 18u "Installer Configuration"
    Pop $1

    ${NSD_CreateLabel} 0 32u 280u 14u "Installation directory:"
    Pop $1

    ${NSD_CreateText} 0 49u 280u 20u "$InstallDirectory"
    Pop $hInstall

    ${NSD_CreateLabel} 0 82u 280u 14u "Main executable (optional):"
    Pop $1

    ${NSD_CreateText} 0 99u 280u 20u "$MainExe"
    Pop $hMainExe

    ${NSD_CreateLabel} 0 132u 280u 14u "NSIS compiler (makensis.exe):"
    Pop $1

    ${NSD_CreateText} 0 149u 220u 20u "$CompilerPath"
    Pop $hCompiler

    ${NSD_CreateBrowseButton} 225u 149u 55u 20u "Browse..."
    Pop $hBrowseCompiler

    ${NSD_OnClick} $hBrowseCompiler BrowseCompiler

    ${NSD_CreateCheckbox} 0 185u 280u 18u "Request administrator privileges"
    Pop $0
    ${NSD_SetState} $0 $AdminRequired

    ${NSD_CreateCheckbox} 0 210u 280u 18u "Create Start Menu shortcut"
    Pop $1
    ${NSD_SetState} $1 $CreateShortcut

    ; Keep checkbox handles in dedicated variables
    StrCpy $R0 $0
    StrCpy $R1 $1

    nsDialogs::SetUserData $0 $AdminRequired

    nsDialogs::Show

FunctionEnd

Function BrowseCompiler

    nsDialogs::SelectFileDialog open "$CompilerPath" "Executable files (*.exe)|*.exe|All files (*.*)|*.*"
    Pop $0

    ${If} $0 != ""
        ${NSD_SetText} $hCompiler $0
    ${EndIf}

FunctionEnd

Function OptionsLeave

    ${NSD_GetText} $hInstall $InstallDirectory
    ${NSD_GetText} $hMainExe $MainExe
    ${NSD_GetText} $hCompiler $CompilerPath

FunctionEnd

; ============================================================
; STEP 4 - BUILD INSTALLER
; ============================================================

Page custom BuildPage

Function BuildPage

    nsDialogs::Create 1018
    Pop $0

    ${If} $0 == error
        Abort
    ${EndIf}

    ${NSD_CreateLabel} 0 0 280u 22u "Build Your Installer"
    Pop $1

    ${NSD_CreateLabel} 0 35u 280u 45u "Your project is ready to compile. Click the button below to generate the NSIS script and build your Windows installer."
    Pop $1

    ${NSD_CreateButton} 65u 100u 160u 30u "Build Installer"
    Pop $hBuild

    ${NSD_OnClick} $hBuild BuildInstaller

    ${NSD_CreateLabel} 0 145u 280u 45u "Ready to build."
    Pop $hStatus

    nsDialogs::Show

FunctionEnd

; ============================================================
; GENERATE NSIS SCRIPT AND COMPILE
; ============================================================

Function BuildInstaller

    ${NSD_SetText} $hStatus "Generating NSIS project script..."

    ; Validate compiler
    IfFileExists "$CompilerPath" compiler_valid
        MessageBox MB_ICONSTOP "makensis.exe was not found. Select your NSIS compiler then Try Again."
        Return

    compiler_valid:

    ; Create generated project
    ClearErrors
    FileOpen $0 "$ProjectScript" w

    IfErrors script_error

    ; Basic configuration
    FileWrite $0 "Unicode True$\r$\n"
    FileWrite $0 "!include $\"MUI2.nsh$\"$\r$\n"
    FileWrite $0 "$\r$\n"

    ; Application details
    FileWrite $0 "Name $\"$AppName$\"$\r$\n"
    FileWrite $0 "Caption $\"$AppName Setup$\"$\r$\n"
    FileWrite $0 "OutFile $\"$OutputExe$\"$\r$\n"
    FileWrite $0 "InstallDir $\"$InstallDirectory$\"$\r$\n"

    FileWrite $0 "VIAddVersionKey $\"ProductName$\" $\"$AppName$\"$\r$\n"
    FileWrite $0 "VIAddVersionKey $\"ProductVersion$\" $\"$AppVersion$\"$\r$\n"
    FileWrite $0 "VIAddVersionKey $\"CompanyName$\" $\"$Publisher$\"$\r$\n"
    FileWrite $0 "VIAddVersionKey $\"FileDescription$\" $\"$Description$\"$\r$\n"

    ${If} $AdminRequired == 1
        FileWrite $0 "RequestExecutionLevel admin$\r$\n"
    ${Else}
        FileWrite $0 "RequestExecutionLevel user$\r$\n"
    ${EndIf}

    FileWrite $0 "!define MUI_ABORTWARNING$\r$\n"
    FileWrite $0 "!insertmacro MUI_PAGE_WELCOME$\r$\n"
    FileWrite $0 "!insertmacro MUI_PAGE_DIRECTORY$\r$\n"
    FileWrite $0 "!insertmacro MUI_PAGE_INSTFILES$\r$\n"
    FileWrite $0 "!insertmacro MUI_PAGE_FINISH$\r$\n"
    FileWrite $0 "!insertmacro MUI_LANGUAGE $\"English$\"$\r$\n"
    FileWrite $0 "$\r$\n"

    ; Main application section
    FileWrite $0 "Section $\"$AppName$\"$\r$\n"
    FileWrite $0 "SetOutPath $\"$$INSTDIR$\"$\r$\n"
    FileWrite $0 "File /r $\"$SourceDirectory\*.*$\"$\r$\n"
    FileWrite $0 "WriteUninstaller $\"$$INSTDIR\Uninstall.exe$\"$\r$\n"

    ; Optional Start Menu shortcut
    ${If} $CreateShortcut == 1

        FileWrite $0 "CreateDirectory $\"$$SMPROGRAMS\$AppName$\"$\r$\n"

        ${If} $MainExe != ""

            FileWrite $0 "CreateShortcut $\"$$SMPROGRAMS\$AppName\$AppName.lnk$\" $\"$$INSTDIR\$MainExe$\"$\r$\n"

        ${EndIf}

    ${EndIf}

    FileWrite $0 "SectionEnd$\r$\n"
    FileWrite $0 "$\r$\n"

    ; Uninstaller
    FileWrite $0 "Section $\"Uninstall$\"$\r$\n"
    FileWrite $0 "Delete $\"$$INSTDIR\Uninstall.exe$\"$\r$\n"

    ${If} $CreateShortcut == 1

        FileWrite $0 "Delete $\"$$SMPROGRAMS\$AppName\$AppName.lnk$\"$\r$\n"
        FileWrite $0 "RMDir $\"$$SMPROGRAMS\$AppName$\"$\r$\n"

    ${EndIf}

    FileWrite $0 "RMDir /r $\"$$INSTDIR$\"$\r$\n"
    FileWrite $0 "SectionEnd$\r$\n"

    FileClose $0

    ; Compile generated installer
    ${NSD_SetText} $hStatus "Compiling installer with makensis.exe. Please wait..."

    ClearErrors

    ExecWait '"$CompilerPath" /V2 "$ProjectScript"' $0

    IfErrors compiler_launch_error

    ${If} $0 == 0

        ${NSD_SetText} $hStatus "SUCCESS! Installer created."

        MessageBox MB_ICONINFORMATION "Installer successfully created!$\r$\n$\r$\nOutput:$\r$\n$OutputExe$\r$\n$\r$\nGenerated NSIS script:$\r$\n$ProjectScript"

        ExecShell "open" "$EXEDIR"

    ${Else}

        ${NSD_SetText} $hStatus "Compilation failed."

        MessageBox MB_ICONSTOP "NSIS Compilation failed! Check the error below.$\r$\n$\r$\nExit code: $0$\r$\n$\r$\nCheck the generated script:$\r$\n$ProjectScript"

    ${EndIf}

    Return

script_error:

    MessageBox MB_ICONSTOP "Unable to create the NSIS project script."
    Return

compiler_launch_error:

    MessageBox MB_ICONSTOP "Unable to launch makensis.exe."

FunctionEnd

; ============================================================
; FINISH PAGE
; ============================================================

!define MUI_FINISHPAGE_TITLE "NSIS Installer Builder"
!define MUI_FINISHPAGE_TEXT "You have finished using NSIS Installer Builder."

!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_LANGUAGE "English"

; ============================================================
; BUILDER APPLICATION SECTION
; ============================================================

Section "-NSIS Installer Builder Application"

    DetailPrint "NSIS Installer Builder started."

SectionEnd

; ============================================================
; END
; ============================================================
