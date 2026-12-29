import std/strformat
import std/Files
import wNim
import osproc
import os

var foldel = r"C:\Program Files (x86)\Steam\steamapps\common\DELTARUNE\"

proc patching(folderprin: string): bool =
  let folderjoc = folderprin & "data.win"
  let original = folderprin / "data_original.win"
  let patch = getAppDir() / "patch_files" / "chapter_select.xdelta"
  let rezultat = folderprin / "data.win"
  if not fileExists(original):
    copyFile(rezultat, original)
  let process_chselect = execShellCmd(fmt"xdelta3.exe -d -f -s ""{original}"" ""{patch}"" ""{rezultat}""")

  for chapter in 1..4:
    let nrcapitol = $chapter
    let folderdepatch = folderprin / fmt"chapter{nrcapitol}_windows\data.win"
    let folderpatchuit = folderprin / fmt"chapter{nrcapitol}_windows\data_ro.win"
    let fisierdelta = getAppDir() / "patch_files" / fmt"chapter{nrcapitol}" / fmt"chapter{nrcapitol}.xdelta"

    let fisiere = fmt"xdelta3.exe -d -f -s ""{folderdepatch}"" {fisierdelta} ""{folderpatchuit}"""
    let patchpebune = execShellCmd(fisiere)
    echo fisiere
    if process_chselect != 0 or patchpebune != 0:
      echo "Pentru un motiv nu s-a putut aplica modul. Verifică versiunea jocului"

    try:
      let jsonuri = fmt"{folderprin}\chapter{nrcapitol}_windows\lang"
      let prezentare = folderprin / "chapter3_windows" / "vid" / "tennaIntroROf1_compressed_28.mp4"
      let cod = execShellCmd(fmt"curl.exe -fsSl -o ""{jsonuri}\lang_ro.json"" https://raw.githubusercontent.com/ners-xd/DELTARUNE-RO/refs/heads/ch1-4/mod/chapter{nrcapitol}/lang_ro.json")
      let video = execShellCmd(fmt"curl.exe -fsSl -o ""{prezentare}"" https://raw.githubusercontent.com/ners-xd/DELTARUNE-RO/refs/heads/ch1-4/mod/chapter3/tennaIntroROf1_compressed_28.mp4")
      if cod != 0:
        echo "Nu s-au putut descărca fișierele."
        result = false
      if video != 0:
        echo "Nu s-a putut descărca videoclipul."
        result = false
    except:
        echo "Eroare: ", getCurrentExceptionMsg()
        result = false
  return true


let app = App(wSystemDpiAware)
let frame = Frame(title="Mod DELTARUNE Română", size=(640, 480))
let panel = Panel(frame)
let mesaj = StaticText(panel, label="Bine ai venit la aplicația de instalare a traducerii DELTARUNE în limba română!")
let mesaj2 = StaticText(panel, label="Pentru a începe, apasă butonul pe care scrie 'Instalează' și totul va fi instalat rapid și automat.")

let butoninstalare = Button(panel, label="Instalează")
let butoninchidere = Button(panel, label="Ieși")

butoninchidere.wEvent_Button do ():
  frame.delete()

butoninstalare.wEvent_Button do ():
      let jocfol = DirDialog(frame, message="Alege unde ai instalat DELTARUNE").display()
      if jocfol.len != 0:
       foldel = jocfol

      if jocfol.len == 0:
        return
      if patching(foldel):
         MessageDialog(frame, "Traducerea a fost instalată!", "Gata", wOk).display()
      else:
         MessageDialog(frame, "Instalarea nu a reușit complet. Vezi mesajele din consolă.", "Eroare", wOk).display()

proc layout() =
  butoninstalare.setPosition(60, 410)
  butoninchidere.setPosition(150, 410)
  mesaj.setPosition(40, 30)
  mesaj2.setPosition(40, 45)

panel.wEvent_size do (): layout()

layout()
frame.center()
frame.show()
app.mainLoop()