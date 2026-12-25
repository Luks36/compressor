import nigui
import osproc
import tinyfiledialogs
app.init()

var file = ""
var window = newWindow("Compressor")
var button = newButton("Choose File")
var types = newComboBox(@["Audio", "Image", "Video"])
var path = newTextBox()
var run = newButton("Compress")
var container = newLayoutContainer(Layout_Vertical)
var row = newLayoutContainer(Layout_Horizontal)

container.add(row)

row.add(button)
button.onClick = proc(event: ClickEvent) =
    let choosen = tinyfd_openFileDialog("Choose File", "")
    file = $choosen
    path.text = file

row.add(path)
path.widthMode = WidthMode_Expand

container.add(types)

container.add(run)
run.onClick = proc(event: ClickEvent) =
    if types.value == "Audio":
       discard execCmd("ffmpeg -i " & quoteShell(file) & " -vn -ac 1 -c:a aac -b:a 48k " & quoteShell(file & ".m4a"))
    elif types.value == "Image":
       discard execCmd("magick mogrify -auto-orient -resize " & quoteShell("1600x1600>") & " -strip -quality 75 -format webp " & quoteShell(file))
    elif types.value == "Video":
        discard execCmd("ffmpeg -y -i " & quoteShell(file) & " -vf " & quoteShell("scale='min(1280,iw)':'min(1280,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2") & " -c:v libx264 -crf 28 -preset slow -pix_fmt yuv420p -c:a aac -b:a 96k -movflags +faststart " & quoteShell(file & ".mp4"))

row.spacing = 20
container.padding = 13
container.spacing = 20
window.add(container)
types.height = 40

window.show()

app.run()