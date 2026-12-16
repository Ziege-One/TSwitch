---------------------------------------------------------------------------
-- TSwitch - Button-Beschriftungen                                       --
--                                                                       --
-- Hier werden die Konfigurationen 1 bis 10 festgelegt. Welche benutzt   --
-- wird, stellt man in den Widget-Einstellungen unter "Konfig" ein.      --
--                                                                       --
--   name    = Titel oben im Vollbild und im Widget                      --
--   button1 = Beschriftung Button 1 ... button8 = Button 8              --
--   taster1 = optional, Verhalten von Button 1 ... taster8 = Button 8:  --
--               nicht gesetzt oder 0 = Schalter (an/aus)                --
--               > 0  = Taster mit Zeit, geht nach der Zeit von selbst   --
--                      wieder aus (100 = 1 Sekunde)                     --
--              -1   = Taster, nur an solange man draufdrueckt           --
--                                                                       --
-- Button 1-4 = linke Spalte, Button 5-8 = rechte Spalte                 --
-- Button 1 schaltet den ersten LS aus den Widget-Einstellungen,         --
-- Button 2 den naechsten usw.                                           --
---------------------------------------------------------------------------

return {
	-- Config 1
	{name = "DGzRS Hecht",
	button1 = "Deckslicht",
	button2 = "Scheinw.",
	button3 = "Positionsl.",
	button4 = "Hecklicht",
	button5 = "Suchschein",
	button6 = "Blaulicht",
	button7 = "Bucklicht",
	button8 = "Toplicht"},
	-- Config 2
	{name = "Beleuchtung2",
	button1 = "Licht21",
	button2 = "Licht22",
	button3 = "Licht23",
	button4 = "Licht24",
	button5 = "Licht25",
	button6 = "Licht26",
	button7 = "Licht27",
	button8 = "Licht28"},
	-- Config 3
	{name = "Lichtboot",
	button1 = "Blaulicht", taster1 = 200,
	button2 = "Radar",     taster2 = 0,
	button3 = "3",         taster3 = 1000,
	button4 = "Horn",      taster4 = -1,
	button5 = "5",         taster5 = 100,
	button6 = "6",         taster6 = 0,
	button7 = "7",         taster7 = 100,
	button8 = "8",         taster8 = 0},
	-- Config 4
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 5
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 6
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 7
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 8
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 9
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
	-- Config 10
	{name = "Licht",
	button1 = "1", button2 = "2", button3 = "3", button4 = "4",
	button5 = "5", button6 = "6", button7 = "7", button8 = "8"},
}
