(*
	create-mailboxes.applescript

	Creates a mailbox tree in Mail.app from a plain list of paths.

	Mailboxes that already exist are left untouched, so the script is safe to
	run again after editing the list. Nothing is ever deleted or moved.

	Usage - Terminal
		osascript create-mailboxes.applescript           report only
		osascript create-mailboxes.applescript dry       report only, explicit
		osascript create-mailboxes.applescript create    actually create

	"dry" always wins. It overrides both "create" and the forceCreate property,
	so it is guaranteed never to touch the account no matter how the file was
	last left. Use it to check the plan before committing to it.

	The keyword is "create", without leading dashes: osascript parses anything
	starting with "-" as one of its own options and exits with
	"illegal option -- -" before the script ever runs.

	Usage - Script Editor
		Just press Run. Without a command line argument the script reports only.
		To create, set forceCreate below to true, run once, then set it back.
		Leaving it on true is not silently dangerous: a terminal run with the
		"dry" keyword still reports only.

	Editing
		Change targetAccount and the list in mailboxList(). Parents must come
		before their children. Nesting uses "/" whatever the server separator is.

		Keep this file plain ASCII and do not use the "not" continuation
		character. AppleScript files are routinely reopened as MacRoman instead
		of UTF-8, which turns any non-ASCII byte into a syntax error.
*)

property targetAccount : "iCloud"

-- Fallback switch for Script Editor, where no command line argument exists.
-- The command line keyword "create" works regardless of this value.
property forceCreate : false

on mailboxList()
	set L to {}
	set end of L to "10 Finanzen"
	set end of L to "10 Finanzen/11 Bank & Zahlungen"
	set end of L to "10 Finanzen/12 Steuern"
	set end of L to "10 Finanzen/13 Versicherungen"
	set end of L to "10 Finanzen/14 Belege & Bestellungen"
	set end of L to "20 Wohnen"
	set end of L to "20 Wohnen/21 Mietwohnung"
	set end of L to "20 Wohnen/22 Haus"
	set end of L to "20 Wohnen/23 Vertraege & Versorger"
	set end of L to "30 Arbeit"
	set end of L to "30 Arbeit/31 Kunden"
	set end of L to "30 Arbeit/32 Akquise & Netzwerk"
	set end of L to "30 Arbeit/33 Buchhaltung"
	set end of L to "30 Arbeit/34 Anstellung"
	set end of L to "30 Arbeit/35 Arbeitsagentur"
	set end of L to "40 Technik"
	set end of L to "40 Technik/41 Software & Lizenzen"
	set end of L to "40 Technik/42 Hardware & Geraete"
	set end of L to "40 Technik/43 Accounts & Sicherheit"
	set end of L to "50 Leben"
	set end of L to "50 Leben/51 Gesundheit & Sport"
	set end of L to "50 Leben/52 Reisen"
	return L
end mailboxList

on run argv
	set doCreate to forceCreate
	set forceDry to false
	try
		repeat with a in argv
			set thisArg to a as text
			if thisArg is "create" then set doCreate to true
			if thisArg is "dry" then set forceDry to true
		end repeat
	end try
	-- "dry" is the last word: it beats both "create" and the forceCreate property.
	if forceDry then set doCreate to false
	return doWork(doCreate)
end run

on doWork(doCreate)
	tell application "Mail"
		if not (exists account targetAccount) then
			set avail to my joinList(name of every account, ", ")
			return "Account not found: " & targetAccount & linefeed & "Available: " & avail
		end if
	end tell
	
	set toCreate to {}
	set present to {}
	set failed to {}
	
	repeat with thisPath in my mailboxList()
		set boxPath to thisPath as text
		if my mailboxExists(boxPath) then
			set end of present to boxPath
		else
			set end of toCreate to boxPath
		end if
	end repeat
	
	if doCreate then
		set created to {}
		repeat with thisPath in toCreate
			set boxPath to thisPath as text
			try
				tell application "Mail"
					tell account targetAccount
						make new mailbox with properties {name:boxPath}
					end tell
				end tell
				set end of created to boxPath
			on error errMsg
				set end of failed to boxPath & "  -> " & errMsg
			end try
		end repeat
		set headline to "CREATED (" & (count of created) & "):"
		set listing to my joinList(created, linefeed)
	else
		set headline to "DRY RUN - nothing was created, nothing was changed."
		set headline to headline & linefeed & "Run again with the word create to apply."
		set headline to headline & linefeed & linefeed
		set headline to headline & "Would create (" & (count of toCreate) & "):"
		set listing to my joinList(toCreate, linefeed)
	end if
	
	set report to "Account: " & targetAccount & linefeed & linefeed
	set report to report & headline & linefeed & listing & linefeed & linefeed
	set report to report & "Already present (" & (count of present) & "):" & linefeed
	set report to report & my joinList(present, linefeed)
	if (count of failed) > 0 then
		set report to report & linefeed & linefeed
		set report to report & "Failed (" & (count of failed) & "):" & linefeed
		set report to report & my joinList(failed, linefeed)
	end if
	return report
end doWork

on mailboxExists(boxPath)
	tell application "Mail"
		try
			get name of mailbox boxPath of account targetAccount
			return true
		on error
			return false
		end try
	end tell
end mailboxExists

on joinList(theList, delim)
	if (count of theList) is 0 then return "  (none)"
	set savedDelims to AppleScript's text item delimiters
	set AppleScript's text item delimiters to delim
	set theText to theList as text
	set AppleScript's text item delimiters to savedDelims
	return theText
end joinList
