-- Run from the extracted preview: lua5.1 /path/to/tests/preview.lua
local A = {}
local now = 1700000000
GetServerTime = function() return now end
InCombatLockdown = function() return false end

for line in io.lines("ForeverRusse/ForeverRusse.toc") do
    if line:match("%.lua$") then assert(loadfile("ForeverRusse/"..line))("ForeverRusse",A) end
end

A:InitDB()
local function eq(actual, expected)
    assert(actual == expected, tostring(actual).." != "..tostring(expected))
end

local list = "#RVL1\nвода́|eau|vada|nom\nводу|eau|vadu|accusatif\nвсе|tous|vsé|pronom\nвсё|tout|vsio|pronom"
eq(A:ImportRVL(list).added,4)
eq(A:ImportRVL(list).unchanged,4)
local entry = A:RVLState().entries["вода"]
for i=1,3 do A:ScheduleReview(entry,true) end
local due = entry.due
eq(A:ImportRVL("#RVL1\nВОДА|de l’eau|va-DA|boisson").updated,1)
eq(A:RVLState().entries["вода"],entry)
eq(entry.fr,"de l’eau")
eq(entry.phonetic,"va-DA")
eq(entry.category,"boisson")
eq(entry.reviews,3)
eq(entry.due,due)
eq(A:ReviewStatus(entry),"mastered")
assert(A:RVLState().entries["воду"])
assert(A:RVLState().entries["все"])
assert(A:RVLState().entries["всё"])

local reading = {id=1,source="Test",russian={title="Вода и дом",objective="Дорога"},french={}}
local _, _, firstTips = A:AdventureQuestNotes(reading)
eq(firstTips[1][8],"вода")
A:RecordAdventureWord("вода","вода́","eau","Exemple\navec |")
local notes = {A:AdventureQuestNotes(reading)}
eq(notes[3][1][8],"дом")
eq(notes[3][2][8],"дорога")
A:RecordAdventureWord("дом")
A:RecordAdventureWord("дорога")
local _, sameTips = A:QuestReadingSections(reading,true,notes)
eq(sameTips,notes[3])

A.db.settings.audio = false
A.db.settings.goldRate = 1.25
A.db.settings.minimapAngle = -45.5
local card = A:Card("друг","ami","nom","test")
A:Grade(card,false)
A:Grade(A:LetterCard(A.alphabet[1]),true)
A:AdventureState().xp = 150
assert(A:AdventureQuestTurnedIn(42))
assert(A:StartAdventure("quest"))
A:RVLState().credits = 1
assert(A:StartRVLMobSession())
assert(A:RVLMobQuestion())

local code = assert(A:ExportBackup())
assert(code:match("^FRU%-SAVE%-1:%x+:%x+$"))
A.db.settings.audio = true
A.db.cards = {}
ForeverRusseAdventureCharacterDB = {turnedIn={[23]=true}}
local live = A.db
local tail = code:sub(-1) == "0" and "1" or "0"
assert(not A:RestoreBackup(code:sub(1,-2)..tail,true))
assert(not A:RestoreBackup(code:sub(1,-3),true))
assert(not A:RestoreBackup("return {account={}}",true))
eq(A.db,live)
assert(ForeverRusseAdventureCharacterDB.turnedIn[23])
InCombatLockdown = function() return true end
assert(not A:RestoreBackup(code,true))
assert(not A:ExportBackup())
InCombatLockdown = function() return false end
A.questRVLIndex = {}
assert(A:RestoreBackup("\n"..code.."\n",false))
eq(A.db,ForeverRusseDB)
eq(A.questRVLIndex,nil)
eq(A.db.settings.audio,false)
eq(A.db.settings.goldRate,1.25)
eq(A.db.settings.minimapAngle,-45.5)
eq(A:FindCard("друг","ami").errors,1)
eq(A.db.letters[A.alphabet[1][1]].streak,1)
eq(A:AdventureState().words["вода"].context,"Exemple\navec |")
eq(A:AdventureState().xp,150)
eq(A:AdventureState().active.kind,"quest")
eq(A:RVLState().entries["вода"].due,due)
assert(A:RVLMobQuestion().choices)
assert(ForeverRusseAdventureCharacterDB.turnedIn[23])
assert(A:RestoreBackup(code,true))
assert(ForeverRusseAdventureCharacterDB.turnedIn[42])
assert(not A:AdventureQuestTurnedIn(42))
eq(ForeverRusseAdventureCharacterDB.turnedIn[23],nil)
print("OK: sauvegarde, restauration, progression RVL1 et priorité des mots de quête")
