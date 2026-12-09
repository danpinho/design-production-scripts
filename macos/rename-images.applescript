(*
    rename-images.applescript

    Batch-renames image files in a selected folder using a structured naming
    convention: {project_id}_{location}_{sequence}.{ext}

    Opens a folder picker, prompts for project ID, location, and starting
    sequence number, then renames all supported image files sorted by
    modification date (oldest first). Sequence numbers are zero-padded
    to three digits. Extensions are preserved and lowercased.

    Supported formats: JPG, JPEG, PNG, HEIC, TIFF, DNG, CR2, ARW, RAF
*)

property supportedExtensions : "jpg jpeg png heic tiff dng cr2 arw raf"

-- Folder selection
set selectedFolder to choose folder with prompt "Ordner mit Bildern auswählen:"
set folderPath to POSIX path of selectedFolder

-- Project ID
set projectIdResponse to display dialog "Projekt-ID (z.B. \"P001\"):" default answer ¬
	"" with title "Bilder umbenennen" buttons {"Abbrechen", "Weiter"} default button "Weiter"
set projectId to text returned of projectIdResponse

if projectId is "" then
	display alert "Projekt-ID darf nicht leer sein." as critical
	return
end if

-- Location
set locationResponse to display dialog "Standort (z.B. \"Brücke\"):" default answer ¬
	"" with title "Bilder umbenennen" buttons {"Abbrechen", "Weiter"} default button "Weiter"
set locationName to text returned of locationResponse

if locationName is "" then
	display alert "Standort darf nicht leer sein." as critical
	return
end if

-- Start sequence
set sequenceResponse to display dialog "Startsequenz:" default answer ¬
	"1" with title "Bilder umbenennen" buttons {"Abbrechen", "Umbenennen"} default button "Umbenennen"
set startSequenceText to text returned of sequenceResponse

try
	set startSequence to startSequenceText as integer
	if startSequence < 1 then error
on error
	display alert "Startsequenz muss eine positive Ganzzahl sein." as critical
	return
end try

-- Build find command with all supported extensions
set findArgs to ""
set AppleScript's text item delimiters to " "
set extList to text items of supportedExtensions
set AppleScript's text item delimiters to ""

repeat with i from 1 to count of extList
	if i > 1 then set findArgs to findArgs & " -o"
	set findArgs to findArgs & " -iname '*." & item i of extList & "'"
end repeat

-- Find matching files sorted by modification date (oldest first)
set shellCommand to "find " & quoted form of folderPath & " -maxdepth 1 -type f \\(" & findArgs & " \\) -exec stat -f '%m %N' {} \\; | sort -n | cut -d' ' -f2-"
set fileListText to do shell script shellCommand

if fileListText is "" then
	display alert "Keine passenden Bilddateien im ausgewählten Ordner gefunden." as informational
	return
end if

set AppleScript's text item delimiters to return
set filePaths to text items of fileListText
set AppleScript's text item delimiters to ""

-- Rename files
set sequenceNumber to startSequence
set renameCount to 0

repeat with filePath in filePaths
	set currentPath to contents of filePath
	
	-- Dateiendung extrahieren
	set AppleScript's text item delimiters to "."
	set pathParts to text items of currentPath
	set AppleScript's text item delimiters to ""
	
	if (count of pathParts) < 2 then
		error "Datei ohne Erweiterung gefunden: " & currentPath
	end if
	
	set fileExtension to do shell script "printf %s " & quoted form of (item -1 of pathParts) & " | tr '[:upper:]' '[:lower:]'"
	set paddedSequence to do shell script "printf '%03d' " & sequenceNumber
	
	set newFileName to projectId & "_" & locationName & "_" & paddedSequence & "." & fileExtension
	set newFilePath to folderPath & newFileName
	
	do shell script "mv " & quoted form of currentPath & " " & quoted form of newFilePath
	
	set sequenceNumber to sequenceNumber + 1
	set renameCount to renameCount + 1
end repeat

display dialog (renameCount as text) & " Bild(er) umbenannt." with title "Bilder umbenennen" buttons {"OK"} default button "OK"
