(*
    create-folder-tree.applescript

    Create a reusable folder structure in a location you choose.
    Open this file in Script Editor and click Run, or run
    osascript macos/create-folder-tree.applescript from the repository root.

    Choose the parent folder. For example, choosing Documents creates
    these two paths under Documents with the default settings:

        Marketing/00-09 Brand/01 Logos/01.01 Wordmarks
        Marketing/00-09 Brand/01 Logos/01.02 Symbols

    To customize the layout, edit rootName and folderPaths below.
    Use a single folder name for rootName. Each quoted path starts
    inside that folder. Separate levels with "/" and omit the root name.
    The numbers are optional and are part of the folder names.

    Only list the deepest folders you need. Missing parents are created
    automatically. You can run the script again to add more folders.
    Existing folders and their contents are preserved. Removing a path
    from the list leaves the corresponding folder on disk.
*)

set rootName to "Marketing"
set folderPaths to {¬
    "00-09 Brand/01 Logos/01.01 Wordmarks", ¬
    "00-09 Brand/01 Logos/01.02 Symbols"}

if rootName is in {"", ".", ".."} or rootName contains "/" then error "Enter a single root folder name."
set parentFolder to choose folder with prompt ("Choose the parent folder for " & rootName)
set rootPath to (POSIX path of parentFolder) & rootName
createFolders(rootPath, folderPaths)

display dialog "Folder structure ready in" & return & rootPath buttons {"Open in Finder", "OK"} default button "OK"
if button returned of result is "Open in Finder" then
    tell application "Finder"
        open (POSIX file rootPath as alias)
        activate
    end tell
end if

on createFolders(rootPath, folderPaths)
    set mkdirCommand to "/bin/mkdir -p"
    repeat with folderPath in folderPaths
        if folderPath starts with "/" or ("/" & folderPath & "/") contains "/../" then
            error "Use a relative path inside the root folder: " & folderPath
        end if
        set mkdirCommand to mkdirCommand & " " & quoted form of (rootPath & "/" & folderPath)
    end repeat
    do shell script mkdirCommand
end createFolders
