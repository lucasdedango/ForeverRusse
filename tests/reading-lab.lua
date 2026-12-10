-- Run from the extracted preview: lua5.1 /path/to/tests/reading-lab.lua
local A = {}
local now = 1700000000
GetServerTime = function() return now end
InCombatLockdown = function() return false end
for line in io.lines("ForeverRusse/ForeverRusse.toc") do
    if line:match("%.lua$") then assert(loadfile("ForeverRusse/"..line))("ForeverRusse",A) end
end

local function eq(actual, expected)
    assert(actual == expected, tostring(actual).." != "..tostring(expected))
end

ForeverRusseDB = {settings={audio=false}, stats={total=42}}
A:InitDB()
local words, letters, reading = A:QuestQuestionCounts()
eq(words,3)
eq(letters,2)
eq(reading,2)
eq(A:On("audio"),false)
eq(A.db.stats.total,42)
eq(A:ReadingLevel(),1)
assert(not A:SetQuestQuestionCount("voiceID",2))
assert(not A:SetQuestQuestionCount("questWordCount",1.5))
assert(not A:SetQuestQuestionCount("questWordCount",-1))
assert(not A:SetQuestQuestionCount("questWordCount",11))
InCombatLockdown = function() return true end
assert(not A:SetQuestQuestionCount("questWordCount",2))
InCombatLockdown = function() return false end

A:AdventureQuestTurnedIn(100)
local state = A:AdventureState()
eq(state.tickets,1)
local challenge, starters = A:StartAdventure("quest")
assert(not challenge and #starters == 3)
challenge = assert(A:StartAdventure("quest",true))
eq(#challenge.questions,7)
eq(challenge.questions[3].kind,"word")
eq(challenge.questions[5].kind,"letter")
eq(challenge.questions[6].kind,"reading")
eq(challenge.questions[7].kind,"reading")
assert(challenge.questions[6].id ~= challenge.questions[7].id)
assert(challenge.questions[6].rule ~= challenge.questions[7].rule)
for _, setting in ipairs(A.questQuestionSettings) do
    assert(A:SetQuestQuestionCount(setting[2],0))
end
A:AdventureQuestTurnedIn(101)
for _, q in ipairs(challenge.questions) do
    eq(A:AnswerAdventure("invalid answer"),nil)
    assert(A:AnswerAdventure(q.correct))
    assert(A:AdvanceAdventure())
end
eq(A:AdventureState().summary.score,7)
eq(A:AdventureState().tickets,1)
assert(not A:StartAdventure("quest"))
eq(state.tickets,1)
eq(A.db.reading.rules[challenge.questions[6].rule].reviews,1)

assert(A:SetQuestQuestionCount("questReadingCount",10))
local readingOnly = assert(A:StartAdventure("quest"))
eq(#readingOnly.questions,10)
local seen = {}
for _, q in ipairs(readingOnly.questions) do
    eq(q.kind,"reading")
    assert(not seen[q.id])
    seen[q.id] = true
end
A:InitDB()
eq(A:AdventureState().active,readingOnly)
local backup = assert(A:ExportBackup())
assert(A:RestoreBackup(backup,false))
eq(A:QuestQuestionCount("questReadingCount"),10)
eq(A:AdventureState().active.questions[1].kind,"reading")
eq(A:ReadingState().rules[challenge.questions[7].rule].reviews,1)
A:AdventureState().active = nil

-- Exercise every authored example and all choices across the four question pools.
local unique, examples = {}, 0
for level, lesson in ipairs(A.readingLessons) do
    eq(A:ReadingLevel(),level)
    local used, ruleQuestion = {}, {}
    repeat
        local q = A:ReadingQuestion(level,used)
        if not q then break end
        assert(not used[q.id])
        used[q.id], used.lastRule = true,q.rule
        assert(q.explanation ~= "" and q.title ~= "")
        assert(#q.choices >= 2 and #q.choices <= 4)
        local correctMatches = 0
        for _, choice in ipairs(q.choices) do
            if choice == q.correct then correctMatches = correctMatches+1 end
        end
        eq(correctMatches,1)
        ruleQuestion[q.rule] = q
    until false
    for _, rule in ipairs(lesson.rules) do
        assert(ruleQuestion[rule])
        A:GradeReading(ruleQuestion[rule],true)
        A:GradeReading(ruleQuestion[rule],true)
    end
    assert(A:ReadingState().completed[lesson.id])
    for _, row in ipairs(lesson.examples) do
        local word = level == 1 and row[5] or level == 2 and row or row[1]
        local key = word.accented.." "..word.fr
        if not unique[key] then examples = examples+1 end
        unique[key] = true
        eq(table.concat(word.syllables),word.accented)
        eq(word.accented:gsub("́",""),word.ru)
        local syllable = assert(word.syllables[word.stress])
        assert(syllable:find("́",1,true) or syllable:find("ё",1,true))
        assert(word.ipa ~= "" and word.cue ~= "" and word.validation ~= "")
    end
end
eq(examples,49)
eq(A:ReadingLevel(),4)
local oldRule = {rule="vowel-series"}
A:GradeReading(oldRule,false)
A:GradeReading(oldRule,false)
now = now+301
eq(A:ReadingQuestion().rule,oldRule.rule)
eq(A:ReadingLevel(),4)
assert(A:ReadingState().completed.vowels)
local answers, errors = A:ReadingLessonStats(A.readingLessons[1])
assert(answers >= 6 and errors == 2)

assert(A:SetQuestQuestionCount("questWordCount",10))
assert(A:SetQuestQuestionCount("questLetterCount",10))
A:AdventureQuestTurnedIn(102)
local maximum = assert(A:StartAdventure("quest"))
eq(#maximum.questions,30)
A:AdventureState().active = nil
C_DateAndTime = {GetSecondsUntilDailyReset=function() return 3600 end}
local daily = assert(A:StartAdventure("daily"))
eq(#daily.questions,5)
eq(daily.questions[3].kind,"word")
eq(daily.questions[5].kind,"letter")
A:AdventureState().active = nil

-- Exercise the tabs and lesson flow with addon-owned frames in a Lua stub.
local frames = {}
local methods = {}
function methods:SetScript(event, fn) self.scripts[event] = fn end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetShown(shown) self.shown = shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:IsShown() return self.shown end
function methods:SetEnabled(enabled) self.enabled = enabled end
function methods:GetStringHeight() return 100 end
function methods:GetFont() return "font",12 end
function methods:SetFont() return true end
function methods:CreateFontString() return CreateFrame("FontString",nil,self) end
function methods:CreateTexture() return CreateFrame("Texture",nil,self) end
function methods:GetWidth() return 1920 end
function methods:GetValue() return self.value or 0 end
function methods:SetValue(value) self.value = value end
function methods:GetNormalFontObject() return nil end
function methods:GetHighlightFontObject() return nil end
function methods:GetDisabledFontObject() return nil end
function methods:GetLeft() return 600 end
function methods:GetRight() return 1090 end
local function noOp() end
CreateFrame = function(kind, _, parent)
    local frame = setmetatable({kind=kind,parent=parent,scripts={},shown=true}, {
        __index=function(_, key) return methods[key] or (key:match("^[A-Z]") and noOp or nil) end,
    })
    frames[#frames+1] = frame
    return frame
end
UIParent = CreateFrame("Frame")
A:ShowTab("adventure")
A.readingButton.scripts.OnClick()
eq(A.tab,"reading")
eq(A.readingUI.pane.parent,A.frame)
assert(A.readingUI.pane:IsShown())
assert(not A.adventureUI.home:IsShown())
A.readingUI.rows[2].open.scripts.OnClick()
eq(A.readingUI.mode,"lesson")
for _, frame in ipairs(frames) do
    if frame.kind == "Button" and frame.text == "S’exercer" then frame.scripts.OnClick(); break end
end
eq(A.readingUI.mode,"quiz")
local quiz = A.readingUI.quiz
for _, button in ipairs(quiz.answers) do
    if button.choice == A.readingUI.question.correct then button.scripts.OnClick(button); break end
end
assert(quiz.feedback:GetText():find(A.readingUI.question.explanation,1,true))
assert(not quiz.listen:IsShown())
quiz.next.scripts.OnClick()
eq(A.readingUI.index,2)
A.homeButton.scripts.OnClick()
assert(not A.readingUI.pane:IsShown())
A.displayButton.scripts.OnClick()
for _, frame in ipairs(frames) do
    if frame.kind == "Button" and frame.parent == A.displaySettings.pane and frame.text == "Défi de quête" then
        frame.scripts.OnClick()
        break
    end
end
local box = A.displaySettings.quest.inputs.questReadingCount
eq(box:GetText(),"10")
box:SetText("2")
box.scripts.OnEnterPressed()
eq(A:QuestQuestionCount("questReadingCount"),2)
print("OK: 49 exemples, quatre leçons, navigation, réglages et exercices de quête")
