--------------------------------------------------------------------------
-- RPProcDataHorde - HORDE seed sets for RPProc (data only, no logic)
--
-- 3.4.0 BASE FILES (12.12.2026): there are TWO base files now. This one
-- seeds HORDE characters (Orc/Troll/Undead flavor). The Alliance seed
-- lives in RPProcDataAlliance.lua. Which one a character uses is
-- decided by RPProcDB.base (per character, default alliance) via
-- /rpp base horde|alliance or the UI button.
--
-- Content rules (Kanon 406/408/409, updated 437):
--   - Troll warrior flavor: "Mon!" slang (Darkspear), dry one-liners
--   - Warlock: demonic core like the Alliance lock, no Alliance flavor
--   - Paladin = UNDEAD (only option on WoW Forever): fights "fuer die
--     Verlassenen!"/"fuer Sylvanas!" but USES THE LIGHT (kept)
--   - Rogue/Mage: Orc or Troll, kept neutral
--   - everything else: generic Horde (Orc/Troll/Undead mix)
--   - similar skills MAY share lines (438): weapon sets are never
--     active at the same time
--   - ".." is a deliberate stylistic ellipsis, NOT a typo (439)
--
-- After the first start the database counts; changes to this file
-- only take effect via /rpp reseed (with /rpp base horde active).
--------------------------------------------------------------------------
RPProc_DataVersionHorde = "2026-12-13a" -- /run print(RPProc_DataVersionHorde) zum Pruefen

RPProc_SeedDataHorde = {

    ------------------------------------------------------------------
    -- GENERAL (13): alle Klassen, Horde-Flavor
    ------------------------------------------------------------------

    ["Begrüßung@General"] = {
        cat = "General",
        chance = 60,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Ey Mon, gut dich zu sehen!",
                "Sei gegrüßt, {ziel} - die Horde vergisst ihre Freunde nicht.",
                "Hallo {ziel}. Was bringt dich zu uns?",
                "Ah, {ziel}! Komm, setz dich ans Feuer.",
            },
            En = {
                "Hey mon, good to see you!",
                "Greetings, {ziel} - the Horde does not forget its friends.",
                "Hello {ziel}. What brings you to us?",
                "Ah, {ziel}! Come, sit by the fire.",
            },
        },
    },

    ["Bereitschaft@General"] = {
        cat = "General",
        chance = 90,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Ich bin bereit, Mon.",
                "Für die Horde - ich bin so weit.",
                "Wann immer du willst.",
                "Mein Beil ist scharf, mein Kopf auch.",
            },
            En = {
                "I be ready, mon.",
                "For the Horde - I am set.",
                "Whenever you be ready.",
                "My axe is sharp, my head too.",
            },
        },
    },

    ["Armbrust abschießen@General"] = {
        cat = "General",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ruhe jetzt, ich ziele, Mon.",
                "Ziel im Visier - und diesmal läufst du nicht weg.",
                "Der Bolzen kennt deinen Namen.",
                "Kein Wind, kein Zweifel - treff!",
            },
            En = {
                "Quiet now, I be aiming, mon.",
                "Target in my sights - you won't run this time.",
                "The bolt knows your name.",
                "No wind, no doubt - strike!",
            },
        },
    },

    ["Mineraliensuche@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        channel = "EMOTE", -- 3.7.0: tracking toggles are quiet emotes
        messages = {
            De = {
                "untersucht den felsigen Untergrund nach Spuren von wertvollen Metallen.",
            },
            En = {
                "examines the rocky ground for traces of valuable metals.",
            },
        },
    },

    ["Kräutersuche@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        channel = "EMOTE", -- 3.7.0: tracking toggles are quiet emotes
        messages = {
            De = {
                "Die Geister zeigen mir, wo es wächst.",
                "Frisches Grün - gut für Tränke, gut für die Seele.",
                "Ah, seltene Blätter - die Ahnen lächeln.",
                "Nichts verdirbt, wenn ich es pflücke.",
            },
            En = {
                "The spirits show me where it grows.",
                "Fresh greens - good for potions, good for the soul.",
                "Ah, rare leaves - the ancestors smile.",
                "Nothing spoils once I pick it.",
            },
        },
    },

    -- 408: Horde-Rassen statt Zwergen-Rassials: Berserker (Troll)
    -- ersetzt Steingestalt, Wille der Verlassenen (Untoter) ersetzt
    -- Schatzsucher.
    ["Berserker@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Jetzt wird's ernst, Mon!",
                "Mein Blut kocht. Wer stirbt zuerst?",
                "Mein Mojo kocht, Mon!",
            },
            En = {
                "Now it gets serious, mon!",
                "My blood boils. Who dies first?",
                "My Mojo's boiling, Mon!",
            },
        },
    },

    ["Rasche Regeneration@General"] = {
        cat = "General",
        chance = 60,
        selfCast = true,
        messages = {
            De = {
                "Brauch 'ne Pause, Mon!",
                "Erst'ma 'ne Pause, Mon!",
            },
            En = {
                "Need'ta rest, mon!",
                "First'a rest, mon!",
            },
        },
    },

    ["Wille der Verlassenen@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Euer Jammern berührt mich nicht - ich bin schon tot.",
                "Der Wille der Verlassenen ist stärker als eure Magie.",
                "Furcht? Kannte ich mal. Vor dem Tod.",
                "Für Sylvanas - nichts hält mich auf.",
            },
            En = {
                "Your whining does not touch me - I be already dead.",
                "The will of the Forsaken is stronger than your magic.",
                "Fear? I knew it once. Before dying.",
                "For Sylvanas - nothing stops me.",
            },
        },
    },

    ["Schießen@General"] = {
        cat = "General",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Der Stab spuckt Feuer, {ziel} - duck dich!",
                "Magie statt Muskeln - und trotzdem wirft's dich um.",
                "Klein, aber schmerzhaft.",
                "Und wieder ein Funke aus mir.",
            },
            En = {
                "The wand spits fire, {ziel} - duck!",
                "Magic instead of muscle - still knocks you down.",
                "Small, but painful.",
                "And another spark from me.",
            },
        },
    },

    -- 406/408: Horde-Song fuer die Jukebox (RPProcSong, Engine 3.3.3+).
    -- Nie direkt getriggert (wie Whisper Emotes); /run RPProcSong()
    -- in Makros treibt das Lied zeilenweise weiter. Dateireihenfolge
    -- = Rezitationsreihenfolge, Halbverse (402-Stil, halbierte Kuplets).
    ["Kampflied der Horde@Song"] = { -- nie direkt getriggert (wie Whisper Emotes)
        cat = "Song",
        chance = 100,
        selfCast = true,
        messages = {
            De = {
                "Hört, Brüder, hört das Lied der Horde,",
                "von Verbannten, die sich eine Heimat erstritten.",
                "Von Orgrimmar rufen die Trommeln, tief in der Nacht,",
                "wo der Kriegshammer hallt und das Feuer noch lacht.",
                "Wir kamen als Verbannte, zerstreut und allein,",
                "heute stehen wir Schulter an Schulter im Reihn.",
                "Und fällt einer von uns, so singt ihm das Lied,",
                "denn die Horde vergisst ihre Toten nicht, niemals nicht.",
                "So hebet die Waffen, die Banner, den Mut -",
                "für Sylvanas, für Thrall und das dunkle Blut.",
            },
            En = {
                "Hear, brothers, hear the song of the Horde,",
                "of exiles who won themselves a home.",
                "From Orgrimmar the war drums are calling through the night,",
                "where the hammer is ringing and torches burn bright.",
                "We came as exiles, scattered and lone,",
                "now we stand shoulder to shoulder, our fate is our own.",
                "And if one of us falls, we sing them this song,",
                "for the Horde never forgets, not for very long.",
                "So raise up your weapons, your banners, your pride -",
                "for the Dark Lady, for Thrall, and the wolf at our side.",
            },
        },
    },

    ["Whisper Emotes@General"] = { -- Override-Pool für Flüstermodus, wird nie direkt getriggert
        cat = "General",
        chance = 100,
        selfCast = true,
        messages = {
            De = {
                ".. murmelt etwas Unverständliches auf Zandalari ..",
                ".. knurrt leise zwischen den Zähnen ..",
                ".. flüstert Worte in einer toten Sprache ..",
                ".. murmelt einen Rhythmus, wie ferne Trommeln ..",
                ".. brummt etwas, das nach einem Flüstern klingt ..",
            },
            En = {
                ".. mumbles something unintelligible in Zandalari ..",
                ".. growls softly between the teeth ..",
                ".. whispers words in a dead language ..",
                ".. murmurs a rhythm like distant drums ..",
                ".. grunts something that sounds like a whisper ..",
            },
        },
    },

    ["Schusswaffe abfeuern@General"] = {
        cat = "General",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Gut gezielt ist halb getroffen, Mon.",
                "Achtung, Blattschuß.",
                "Ruhe, ich ziele, Mon.",
                "Ziel im Visier, Mon.",
                "Der trifft, und zwar zwischen die Augen, Mon!",
            },
            En = {
                "Well aimed is half hit..",
                "Careful, loose shot.",
                "Quiet, I'm aiming..",
                "Target in my sights.",
                "That one lands right between the eyes!",
            },
        },
    },

    ["Bogenschuss@General"] = {
        cat = "General",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Gut gezielt ist halb getroffen, Mon.",
                "Achtung, Blattschuß.",
                "Ruhe, ich ziele, Mon.",
                "Ziel im Visier, Mon.",
                "Der trifft, und zwar zwischen die Augen, Mon!",
            },
            En = {
                "Well aimed is half hit..",
                "Careful, loose shot.",
                "Quiet, I'm aiming..",
                "Target in my sights.",
                "That one lands right between the eyes!",
            },
        },
    },

    ["Werfen@General"] = {
        cat = "General",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Vorsicht, {ziel}, Scharf!",
                "Wurfaxt fliegt - Kopf runter!",
                "Meine Hand ist schneller als dein Auge.",
                "Das bleibt stecken, versprochen.",
            },
            En = {
                "Attention, {ziel}, sharp!",
                "Throwing axe incoming - heads down!",
                "My hand be faster than your eye.",
                "It will stick, promised.",
            },
        },
    },
    ------------------------------------------------------------------
    -- HEXENMEISTER (6): dämonischer Kern 1:1 wie der Gnom-Hexer des
    -- Allianz-Seeds (408), nur ohne Allianz-Flavor - Dämonisch ist
    -- Dämonisch, egal welche Fraktion ruft.
    ------------------------------------------------------------------

    ["Schattenblitz@Warlock"] = {
        cat = "Warlock",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Zhargul vor'kaz, {ziel}!",
                "Lok Amanalar karaman, {ziel}. Tor belanka kar.",
                "Xul'gathar!",
                "Ashjrethul belankar arakal, ashj lok kar adare, {ziel}.",
                "Zhargul... vor'kaz, {ziel}!",
            },
            En = {
                "Zhargul vor'kaz, {ziel}!",
                "Lok Amanalar karaman, {ziel}. Tor belanka kar.",
                "Xul'gathar!",
                "Ashjrethul belankar arakal, ashj lok kar adare, {ziel}.",
                "Zhargul... vor'kaz, {ziel}!",
            },
        },
    },
    ["Verderbnis@Warlock"] = {
        cat = "Warlock",
        chance = 20,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ver'gul thal'kaz, {ziel}!",
                "Tor Modas gulamir modas Mishunadare, {ziel}.",
                "Kar zenn ur zar zennshi, {ziel}.",
                "Thal'kaz... ver'gul, {ziel}!",
                "Laz tor zar danashj, {ziel}, rethul orah adare revola.",
            },
            En = {
                "Ver'gul thal'kaz, {ziel}!",
                "Tor Modas gulamir modas Mishunadare, {ziel}.",
                "Kar zenn ur zar zennshi, {ziel}.",
                "Thal'kaz... ver'gul, {ziel}!",
                "Laz tor zar danashj, {ziel}, rethul orah adare revola.",
            },
        },
    },
    ["Fluch der Pein@Warlock"] = {
        cat = "Warlock",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Nath'zulor, {ziel}!",
                "Adare thorje faramos, {ziel}.",
                "Nath'zulor. Tor sorankar laz Zenn adare.",
                "Parn lek alar Arakalada, {ziel}. Me rikk lok Theramas.",
                "Zulor nath'kaz, {ziel}!",
            },
            En = {
                "Nath'zulor, {ziel}!",
                "Adare thorje faramos, {ziel}.",
                "Nath'zulor. Tor sorankar laz Zenn adare.",
                "Parn lek alar Arakalada, {ziel}. Me rikk lok Theramas.",
                "Zulor nath'kaz, {ziel}!",
            },
        },
    },
    ["Furcht@Warlock"] = {
        cat = "Warlock",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Kiz'zharn, {ziel}!",
                "Zila shi, {ziel}. Tor adare ashj.",
                "Kiz'zharn. Karkun Zennshinagas aman tor tor ashj kieldaz.",
                "No me kiel arakalada, {ziel} - za modas lek zar.",
            },
            En = {
                "Kiz'zharn, {ziel}!",
                "Zila shi, {ziel}. Tor adare ashj.",
                "Kiz'zharn. Karkun Zennshinagas aman tor tor ashj kieldaz.",
                "No me kiel arakalada, {ziel} - za modas lek zar.",
            },
        },
    },
    ["Verbrennen@Warlock"] = {
        cat = "Warlock",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Zhul'khorim, {ziel}!",
                "Modas adare modas Zennshinagas, {ziel}.",
                "Zhul'khorim! Sorankar archim me, sorankar modas me.",
                "Modas lek kiel alar Amanare, {ziel}.",
            },
            En = {
                "Zhul'khorim, {ziel}!",
                "Modas adare modas Zennshinagas, {ziel}.",
                "Zhul'khorim! Sorankar archim me, sorankar modas me.",
                "Modas lek kiel alar Amanare, {ziel}.",
            },
        },
    },
    ["Lebensentzug@Warlock"] = {
        cat = "Warlock",
        chance = 20,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Vaz'kular, {ziel}!",
                "Ante Adare gul modas maladath Zennshinagas, {ziel}.",
                "Vaz'kular... me modas faramos, ruk tichar za orah rakkas rethul.",
                "Tor adare ruk shi, {ziel}. Zenn Tichar. Zenn Arakalada.",
            },
            En = {
                "Vaz'kular, {ziel}!",
                "Ante Adare gul modas maladath Zennshinagas, {ziel}.",
                "Vaz'kular... me modas faramos, ruk tichar za orah rakkas rethul.",
                "Tor adare ruk shi, {ziel}. Zenn Tichar. Zenn Arakalada.",
            },
        },
    },
    ------------------------------------------------------------------
    -- KRIEGER (22): Troll-Krieger der Dunkelspeere (408):
    -- De-Zeilen 1:1 aus Sebastians Troll-Krieger-SV importiert
    -- (407), Zwergen-Allianz-Reste gefiltert, En-Pools als
    -- Uebersetzung ergaenzt. excludeAnimals-Flags wie in der SV.
    ------------------------------------------------------------------

    ["Spott@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ey, {ziel}!",
                "Kommst du her, Mon!",
                "Willst du wohl?!",
                "Schau mich an, {ziel}!",
                "Dein Kopf, auf 'nem Spieß, {ziel}!",
                "Kopfnuss gefällig, Mon?",
                "Von dir will ich'n Stück, {ziel}!",
                "Du willst'n Stück von mir, Mon?!",
                "Wer hat noch nich', wer will nochma!",
            },
            En = {
                "Hey, {ziel}!",
                "Come over here, mon!",
                "You want a piece of me?!",
                "Look at me, {ziel}!",
                "Your head, on a spike, {ziel}!",
                "Headbutt, anyone?",
                "I want a piece of you, {ziel}!",
                "You want a piece of me, mon?!",
                "Who hasn't had one yet, who wants another!",
            },
        },
    },
    ["Blutrausch@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = true,
        messages = {
            De = {
                "TAZ'DINGO!",
                "Jetzt wird's ernst, Mon!",
                "Mein Blut kocht. Wer stirbt zuerst?",
                "Mein Mojo kocht, Mon!",
            },
            En = {
                "TAZ'DINGO!",
                "Now it gets serious, mon!",
                "My blood boils. Who dies first?",
                "My Mojo's boiling, Mon!",
            },
        },
    },
    ["Kniesehne@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Nich' so schnell, {ziel}!",
                "Auf die Sehne!",
                "Schnipp Schnapp, Sehne ab!",
                "Immer langsam, {ziel}!",
            },
            En = {
                "Not so fast, {ziel}!",
                "Right on the tendon!",
                "Snip snap, tendon off!",
                "Slow down, {ziel}!",
            },
        },
    },
    ["Donnerknall@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = true,
        cooldown = 10,
        messages = {
            De = {
                "Jetzt knallt's, Mon!",
                "Lass' tanzen, Mon!",
                "TAZ'DINGO!",
                "Mein Voodoo knallt, Mon!",
                "Hört' die Trommeln, Mon!",
            },
            En = {
                "Now it goes bang, mon!",
                "Let's dance, Mon!",
                "TAZ'DINGO!",
                "My Voodoo's explosive, Mon!",
                "Listen to the drums, Mon!",
            },
        },
    },
    ["Schildwall@Warrior"] = {
        cat = "Warrior",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "Ich werd' nich' wanken, Mon!",
                "Ich werd' nich' straucheln, Mon!",
                "Bis hier hin, un' nich' weiter, Mon!",
                "An mir kommst du nich' vorbei, Mon!",
                "Kraft und Ehre, Mon!",
                "Heute ist nich' der Tag, Mon!",
                "Ich bin die Wand, an der du zerschellst, Mon!",
            },
            En = {
                "I will not falter, mon!",
                "I will not stumble, mon!",
                "Up to here, and not one step further, mon!",
                "You won't get past me, mon!",
                "Strength and Honor, mon!",
                "Today is not the day, mon!",
                "I'm da wall you shatter against, mon!",
            },
        },
    },
    ["Siegesrausch@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = true,
        messages = {
            De = {
                "Der Mojo gehört mir, Mon.",
                "Nächster, Mon.",
                "Atme, Mon. Gleich geht's weiter.",
                "Ein wenig haben's die Loa erlaubt.",
            },
            En = {
                "Da mojo's mine now, mon.",
                "Next, mon.",
                "Breathe, mon. We go again soon.",
                "De loa allowed a little of dat.",
            },
        },
    },
    ["Heldenhafter Stoß@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        cooldown = 10,
        excludeAnimals = true,
        messages = {
            De = {
                "Friss das, {ziel}!",
                "Nimm das, {ziel}!",
                "Ich halbier' dich, {ziel}!",
                "Dir zeig' ich's, {ziel}!",
            },
            En = {
                "Eat that, {ziel}!",
                "Take that, {ziel}!",
                "I'll halve you, {ziel}!",
                "I'll show you, {ziel}!",
            },
        },
    },
    ["Zerschmettern@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Stirb!",
                "ZERSCHMETTERT!",
                "Deine Knochen brechen wie trockne Zweige, {ziel}!",
            },
            En = {
                "Die!",
                "SHATTERED!",
                "Your bones break like dry twigs, {ziel}!",
            },
        },
    },
    ["Gegenschlag@Warrior"] = {
        cat = "Warrior",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "Kommt nur her!",
                "Ich nehm's mit euch allen auf!",
                "Ich hack' euch in Stücke!",
                "Nich' mit mir, Mon.",
                "Gerade nochma'.",
                "Euer Voodoo is zu langsam, Mon.",
            },
            En = {
                "Just come over here!",
                "I'll take on all of you!",
                "I'll shredd' ya'll to pieces!",
                "Not with me, mon.",
                "Once more, den.",
                "Your voodoo's too slow, mon.",
            },
        },
    },
    ["Sturmangriff@Warrior"] = {
        cat = "Warrior",
        chance = 20,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "TAZ'DINGO! Jetzt wird's blutig, Mon!",
                "Eure Köpfe zieren bald unsere Hütten, Mon!",
                "Kein Entkommen vor der Wut der Dunkelspeere!",
                "Stehn bleiben, {ziel}. Dauert nur kurz, Mon.",
            },
            En = {
                "TAZ'DINGO! Now it gets bloody, mon!",
                "Your heads will soon adorn our huts, mon!",
                "No escape from the rage of the Darkspear!",
                "Hold still, {ziel}. Won't take long, mon.",
            },
        },
    },
    ["Hinrichten@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        excludeAnimals = true,
        messages = {
            De = {
                "Bwonsamdi wartet.",
                "Sag den Ahnen, ich lasse schön grüßen.",
                "Zu spät, {ziel}.",
                "War einfacher als g'dacht, {ziel}.",
                "Und jetz' stirb', {ziel}.",
            },
            En = {
                "Bwonsamdi is waiting.",
                "Tell the ancestors I send my regards.",
                "Too late, {ziel}.",
                "Easier than expected, {ziel}.",
                "And now die, {ziel}.",
            },
        },
    },
    ["Entwaffnen@Warrior"] = {
        cat = "Warrior",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        excludeAnimals = true,
        messages = {
            De = {
                "Au! Gib mir das, Mon!",
                "Her damit, Mon!",
                "Uh schick, kann ich ma' seh'n?",
                "Gib das her, du verletzt noch jemand, Mon!",
                "Zeig' ma' her, was hast du denn da, {ziel}?",
                "Zeig' ma' her, das Spielzeug, Mon.",
            },
            En = {
                "Ouch! Give me that, mon!",
                "Hand it over, mon!",
                "Ooh shiny, can I take a look?",
                "Give it here, you'll hurt someone!",
                "Show me, what have you got there, {ziel}?",
                "Let me see that little toy, mon.",
            },
        },
    },
    ["Spalten@Warrior"] = {
        cat = "Warrior",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Hahaa!",
                "Ein Hieb, viele Wunden!",
                "Wer noch steht, stellt sich hinten an!",
            },
            En = {
                "Hahaa!",
                "One swing, many wounds!",
                "Whoever still stands, get in line!",
            },
        },
    },
    ["Verwunden@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ey Mon, verteil' deine Organe nich' überall!",
                "Ey Mon, spritz hier nich' alles voll Eingeweide!",
                "Ey Mon, alles auf die neuen Stiefel!",
                "Ich hack' dich in Stücke, Mon!",
                "Ey Mon! Blut' mir nich' die Stiefel voll!",
                "Ey Mon, ich schlitz dich auf, {ziel}!",
                "Heut' gibt's Gehacktes Mon, du bist eingelad'n, {ziel}!",
            },
            En = {
                "Hey mon, don't scatter your organs everywhere!",
                "Hey mon, don't splash gore all over the place!",
                "Hey mon, right onto my new boots!",
                "I'll hack you to pieces, mon!",
                "Hey mon! Don't bleed on my boots!",
                "Hey mon, I'll slit you open, {ziel}!",
                "Minced meat today, mon, you're invited, {ziel}!",
            },
        },
    },
    ["Schildschlag@Warrior"] = {
        cat = "Warrior",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Friss mein' Schild, Mon!",
                "Friss das, Mon!",
                "Nimm das, Mon!",
                "Auf die Zwölf, Mon!",
                "Voll reingelauf'n, Mon!",
                "Voll aufs Maul, Mon!",
                "Das gibt Kopfweh, Mon!",
                "Das gibt 'ne Beule, Mon!",
            },
            En = {
                "Eat my shield, mon!",
                "Eat this, mon!",
                "Take that, mon!",
                "Right on the twelve, mon!",
                "Ran straight into it, mon!",
                "Full on the mouth, mon!",
                "That'll give you a headache, mon!",
                "That'll leave a bump, mon!",
            },
        },
    },
    ["Demoralisierungsruf@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = true,
        messages = {
            De = {
                "Ist das schon alles, Mon?!",
                "Ich lach' euch ins G'sicht, Mon!",
                "Kein Zoll breit z'rück, Mon!",
                "Ich werd' nich' weich'n, Mon!",
                "Kraft und Ehre, Mon!",
            },
            En = {
                "Is that all you've got?!",
                "Me be laughin in ya faces, mon!",
                "Not one inch back, mon!",
                "Be will not yield, mon!",
                "Strength and honor, mon!",
            },
        },
    },
    ["Rache@Warrior"] = {
        cat = "Warrior",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Hah!",
                "Ney!",
                "Hahah!",
                "Hast'e g'dacht, Mon!",
                "Hoo ya!",
                "Versuch's nochmal, Mon!",
                "So nich', Mon!",
            },
            En = {
                "Hah!",
                "Nah!",
                "Hahah!",
                "You wish, mon!",
                "Hoo ya!",
                "Try again, mon!",
                "Not like that, mon!",
            },
        },
    },
    ["Schlachtruf@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = true,
        cooldown = 30,
        messages = {
            De = {
                "TAZ'DINGO!",
                "Euer Voodoo ist schwach! Kämpft gegen mich!",
                "Für die Dunkelspeere, Mon!",
                "De Loa fordern euren Tod, Mon!",
                "Bwonsamdi wartet schon auf eure Seelen!",
            },
            En = {
                "TAZ'DINGO!",
                "Your voodoo is weak! Fight me!",
                "For the Darkspear, mon!",
                "De Loa demand your death, mon!",
                "Bwonsamdi already awaits your souls!",
            },
        },
    },
    ["Schildhieb@Warrior"] = {
        cat = "Warrior",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Halt den Mund, Mon!",
                "Ich zauber dir gleich'n Ring um die Aug'n, Mon!",
                "Klappe zu, Mon!",
                "Hör' auf zu fuchteln, Mon!",
                "Ah, ah, ah!",
                "Haste g'dacht, Mon!",
                "Still!",
                "Ney, so nich'!",
            },
            En = {
                "Shut your mouth, mon!",
                "I'll give you a ring around the eyes in a moment, Mon!",
                "Trap shut, mon!",
                "Out-hexed, mon!",
                "Ah, ah, ah!",
                "You wish, mon!",
                "Quiet!",
                "Nah, not like that, mon!",
            },
        },
    },
    ["Überwältigen@Warrior"] = {
        cat = "Warrior",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Hoo!",
                "Zack!",
                "Erwischt!",
                "Zu langsam, Mon!",
                "Auf die Zwölf, Mon!",
                "Ich spalt' dir den Schädel, Mon!",
            },
            En = {
                "Hoo!",
                "Zap!",
                "Gotcha!",
                "Too slow, mon!",
                "Right on the twelve, mon!",
                "I'll split your skull, mon!",
            },
        },
    },
    ["Drohruf@Warrior"] = {
        cat = "Warrior",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "JETZT habt ihr mich wütend gemacht, Mon!",
                "Jetzt werd' ich aber langsam sauer, Mon!",
                "Ihr wollt euch mit MIR anlegen?!",
                "Hahahaa, so macht das Laune, Mon!",
                "Endlich, fast schon eine Herausforderung, Mon!",
                "Ich bin TOD! Ich bin VERDERBEN!",
                "Tod, Verderben, Fluch über euch, Mon!",
                "Ihr wollt mir ans Leder? Das ich nicht lache, Mon!",
            },
            En = {
                "NOW you've made me angry, mon!",
                "I'm slowly getting mad now, mon!",
                "You want to mess with ME?!",
                "Hahahaa, now that's fun, mon!",
                "Finally, almost a challenge, mon!",
                "I am DEATH! I am DOOM!",
                "Death, doom, a curse upon you, mon!",
                "You want a piece of me? As if I'd laugh, mon!",
            },
        },
    },
    ["Rüstung zerreißen@Warrior"] = {
        cat = "Warrior",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        cooldown = 10,
        messages = {
            De = {
                "Die Rüstung ist schwach, hier..., und hier!",
                "Die Rüstung ist schwach unter den Achseln!",
                "Die Rüstung ist schwach am Hals!",
                "Das soll Rüstung sein, Mon?!",
                "Das sind ja mehr Löcher als Rüstung, Mon!",
                "Diese Fetzen nennst du Rüstung, Mon?!",
                "Ich zerleg' dich, Stück für Stück, Mon!",
            },
            En = {
                "The armor is weak, here..., and here!",
                "The armor is weak under the arms!",
                "The armor is weak at the neck!",
                "You call that armor, mon?!",
                "That's more holes than armor, mon!",
                "You call these rags armor, mon?!",
                "I'll take you apart, piece by piece, mon!",
            },
        },
    },
    ------------------------------------------------------------------
    -- JÄGER (27): generischer Horde-Flavor (Ork/Troll/Untote-Mix)
    ------------------------------------------------------------------

    ["Ablenkender Schuss@Hunter"] = {
        cat = "Hunter",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ey, {ziel} - Guck hier her, Mon!",
                "Hey! Ich bin deine Beute, Mon!",
            },
            En = {
                "Ey, {ziel} - Look over 'ere, mon!",
                "Hey! Me be ya prey, mon!",
            },
        },
    },
    ["Arkaner Schuss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Die Geister reit'n de Pfeil, Mon.",
                "Gesegnet von die Loa, Mon.",
                "De' Pfeil 'at Voodoo, Mon.",
            },
            En = {
                "The spirits ride dis arrow, mon.",
				"Blessed by de loa, mon.",
                "Dis arrow 'as voodoo, mon.",
            },
        },
    },
    ["Aspekt des Affen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Wie da Affe, Mon!",
                "Ich werd' tanzen, Mon!",
            },
            En = {
                "As de ape, mon!",
                "Me be dancing, mon!",
            },
        },
    },
    ["Aspekt des Falken@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Ich 'ab die schärfsten Aug'n, Mon.",
                "Ich seh' scharf un' weit, Mon.",
                "Wie da Falke, Mon.",
            },
            En = {
                "Me' 'ave da sharpest eyes, mon.",
                "Me see sharp an' far, mon.",
                "As da falcon, mon.",
            },
        },
    },
    ["Aspekt des Geparden@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Schnell wie da Gepard, Mon.",
                "Keiner rennt schneller, Mon.",
                "Da schnellste unta da Sonne, Mon.",
                "Wie da Wind, Mon.",
            },
            En = {
                "Fast as da cheetah, mon.",
                "Nobody runs faster, mon.",
                "Da fastest unda de sun, mon.",
                "As da wind, mon.",
            },
        },
    },
    ["Aspekt des Rudels@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
			    "Wir werd'n schnell sein, Mon.",
                "Wie da Wind, Mon.",
            },
            En = {
                "We be fast, mon.",
                "As da wind, mon.",
            },
        },
    },
    ["Augen des Wildtiers@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Ich sehe mit den Augen der Bestie.",
            },
            En = {
                "Me be seeing trough da eyes of da beast.",
            },
        },
    },
    ["Erschütternder Schuss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Stopp ma', Mon.",
                "Mach' langsam, Mon.",
                "Nich' so schnell, Mon.",
            },
            En = {
                "Stop, mon.",
                "Slow down, mon.",
                "Not dis fast, mon.",
            },
        },
    },
    ["Gezielter Schuss@Hunter"] = {
        cat = "Hunter",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Zwisch'n die Aug'n, {ziel}, Mon!",
                "Ich seh' dich, Mon!",
                "Ruhig halten, Mon!",
            },
            En = {
                "Between de eyes, {ziel}, mon!",
                "Me see u, mon!",
                "Steady, mon!",
            },
        },
    },
    ["Humanoide aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        channel = "EMOTE", -- 3.7.0: tracking toggles are quiet emotes
        messages = {
            De = {
                "hält die Augen nach Spuren anderer Zweibeiner offen.",
                "sucht in der Umgebung nach Spuren anderer Zweibeiner.",
            },
            En = {
                "keeps an eye out for other bipedally creatures.",
                "searches the area for traces of other bipedally creatures.",
            },
        },
    },
    ["Mal des Jägers@Hunter"] = {
        cat = "Hunter",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        petRequired = true, -- "Fass!" nur, wenn das Pet wirklich zuschlagen kann
        messages = {
            De = {
                "Fass, Mon!",
                "Schnapp dir {ziel}!",
                "Beiß, Mon!",
                "Und los, Mon!",
                "Hol dir {ziel}!",
                "Auf geht's, Mon!",
                "Geh', spiel mit {ziel}!",
            },
            En = {
                "Sic 'em, mon!",
                "Go get {ziel}!",
                "Bite, mon!",
                "And go, mon!",
                "Fetch {ziel}!",
                "Off we go, mon!",
                "Go play with {ziel}!",
            },
        },
    },
    ["Mehrfachschuss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Drei für einen...",
                "Alle auf einmal...",
            },
            En = {
                "Three for the price of one...",
                "All at once...",
            },
        },
    },
    ["Mungobiss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
			    "Ich durchlöcher dich, {ziel}!",
                "Sag deiner Rüstung tschüss, {ziel}!",
            },
            En = {
			    "Gonna put holes in u, {ziel}!",
                "Say goodbye to your armor, {ziel}!",
            },
        },
    },
    ["Mungobiss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Hah!",
                "Ney!",
                "Hahah!",
                "Hoo ya!",
                "So nich', Mon!",
            },
            En = {
                "Hah!",
                "Ney!",
                "Hahah!",
                "Hoo ya!",
                "Not like that, mon!",
            },
        },
    },
    ["Rückzug@Hunter"] = {
        cat = "Hunter",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ey, {ziel}, so nich, Mon.",
                "Oha!",
                "Ups!",
                "Ey, Abstand halten, Mon!",
            },
            En = {
                "Ey, {ziel}, not like that, mon.",
                "Oha!",
                "Oops!",
                "Ey, keep your distance, mon!",
            },
        },
    },
    ["Schlangenbiss@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Dis wird weh' tun, Mon!",
                "Dis wird beiss'n, Mon!",
            },
            En = {
                "Dis will hurt, mon!",
                "Dis will bite, mon!",
            },
        },
    },
    ["Tier freigeben@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        petRequired = true, -- "Fass!" nur, wenn das Pet wirklich zuschlagen kann
        messages = {
            De = {
                "Auf dein' Platz, Mon.",
                "Bis gleich, Mon.",
                "Ruh' dich aus, Mon.",
            },
            En = {
                "To ya place, mon.",
                "See you soon, mon.",
                "Take a rest now, mon.",
            },
        },
    },
    ["Tier füttern@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        petRequired = true, -- "Fass!" nur, wenn das Pet wirklich zuschlagen kann
        messages = {
            De = {
                "Hier, eine Kleinigkeit für dich..",
                "Wer ist ein Feiner? Hier, für dich..",
                "Gut gemacht! Hier hast du was..",
            },
            En = {
                "Here, a little something for you..",
                "Who's a good boy? Here, for you..",
                "Well done! Here, have some..",
            },
        },
    },
    ["Tier heilen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        petRequired = true, -- "Fass!" nur, wenn das Pet wirklich zuschlagen kann
        messages = {
            De = {
                "Hier, gleich geht's dir besser, Mon.",
                "Ruuhig, ich kümmer' mich d'rum, Mon.",
                "Ganz ruhig, ich bin da, Mon.",
            },
            En = {
                "Here, you'll feel better soon, mon.",
                "Eaaasy, I'll take care of it, mon.",
                "Nice and calm, I'm here, mon.",
            },
        },
    },
    ["Tier rufen@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        selfCast = true,
        petRequired = true, -- "Fass!" nur, wenn das Pet wirklich zuschlagen kann
		spell = false,
        messages = {
            De = {
                "Hiieer her, Mon!",
                "Bei Fuß, Mon!",
                "Komm' her, Mon!",
                "Zuurück, Mon!",
            },
            En = {
                "Heeere, come, mon!",
                "By my heel, mon!",
                "Come here, mon!",
                "Baaack, mon!",
            },
        },
    },
    ["Tier wiederbeleben@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        petRequired = false,
        messages = {
            De = {
                "Bin schon da, ich hab dich, Mon.",
                "Wird gleich besser, Mon.",
                "Lass mich mal sehen, wird gleich besser, Mon.",
                "Ich kümmer' mich um dich, Mon.",
                "Das haben wir gleich, bleib ruhig, Mon.",
            },
            En = {
                "I'm here, I've got you, mon.",
                "You'll feel better soon, mon.",
                "Let me take a look, you'll be better in a moment, mon.",
                "I'll take care of you, mon.",
                "We'll fix this right away, stay calm, mon.",
            },
        },
    },
    ["Untote aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        channel = "EMOTE", -- 3.7.0: tracking toggles are quiet emotes
        messages = {
            De = {
                "hält die Augen nach Spuren untoter Kreaturen offen.",
                "sucht in der Umgebung nach Spuren untoter Kreaturen.",
            },
            En = {
                "keeps an eye out for traces of undead creatures.",
                "searches the area for traces of undead creatures.",
            },
        },
    },
    ["Wildtier ängstigen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Buh!",
            },
            En = {
                "Buh!",
            },
        },
    },
    ["Wildtiere aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        channel = "EMOTE", -- 3.7.0: tracking toggles are quiet emotes
        messages = {
            De = {
                "hält die Augen nach Spuren wilder Kreaturen offen.",
                "sucht in der Umgebung nach Spuren wilder Kreaturen.",
            },
            En = {
                "keeps an eye out for traces of wild creatures.",
                "searches the area for traces of wild creatures.",
            },
        },
    },
    ["Wildtier zähmen@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        messages = {
            De = {
                "Chill, Mon - ich mein's gut mit dir.",
                "Chill, Mon - ich mein's nich' bös'.",
                "Brav, Mon.",
            },
            En = {
                "Chill, mon - I mean you well.",
                "Chill, mon - I mean you no harm.",
				"Steady, mon.",
            },
        },
    },
    ["Zurechtstutzen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ich stutz' dir die Flüg'l, {ziel}!",
                "Nich' so schnell, {ziel}!",
            },
            En = {
                "I'll clip ya wings, {ziel}!",
                "Not so fast, {ziel}!",
            },
        },
    },
    ------------------------------------------------------------------
    -- MAGIER (12): Ork oder Troll (408) - rassenneutral gehalten
    ------------------------------------------------------------------

    ["Arkane Explosion@Mage"] = {
        cat = "Mage",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "FASSELLOS - reißt euch am Kopf fest!",
                "Rohes Arkana entlädt sich - zurück, ihr Narren!",
                "Ein Knall und alle fliegen.",
            },
            En = {
                "UNBOUND ARCANA - hold on to your heads!",
                "Raw arcane discharges - back, you fools!",
                "One bang and everyone flies.",
            },
        },
    },
    ["Arkane Geschosse@Mage"] = {
        cat = "Mage",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Geschoss auf Geschoss - mein Mana kennt kein Erbarmen.",
                "Arkane Pfeile folgen dir, {ziel}. Überall hin.",
                "Du läufst, ich ziele nach - einfach dran bleiben.",
            },
            En = {
                "Missile after missile - my mana knows no mercy.",
                "Arcane arrows follow you, {ziel}. Everywhere.",
                "You run, I aim after - just stay tuned.",
            },
        },
    },
    ["Arkane Intelligenz@Mage"] = {
        cat = "Mage",
        chance = 45,
        selfCast = false,
        messages = {
            De = {
                "Hier, ein klarer Kopf - nutze ihn weise, {ziel}.",
                "Arkane Intelligenz für dich. Denken hilft im Kampf.",
                "Ein Funken Genie für die Horde!",
            },
            En = {
                "Here, a clear head - use it wisely, {ziel}.",
                "Arcane intellect for you. Thinking helps in battle.",
                "A spark of genius for the Horde!",
            },
        },
    },
    ["Essen herbeizaubern@Mage"] = {
        cat = "Mage",
        chance = 5,
        selfCast = true,
        messages = {
            De = {
                "Frisch gezaubert - schmeckt fast wie echtes Brot.",
                "Manakostet, aber der Magen knurrt.",
                "Guten Appetit - ich hab's halt mal hergezaubert.",
            },
            En = {
                "Freshly conjured - tastes almost like real bread.",
                "Costs mana, but the stomach growls.",
                "Enjoy - I just conjured it up.",
            },
        },
    },
    ["Feuerball@Mage"] = {
        cat = "Mage",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "FEUERBALL - Heiß unterwegs!",
                "Brennende Grüße aus Orgrimmar, {ziel}!",
                "Das hier ist kein Streichholz!",
            },
            En = {
                "FIREBALL - hot on the way!",
                "Burning greetings from Orgrimmar, {ziel}!",
                "Dis one is no matchstick!",
            },
        },
    },
    ["Feuerschlag@Mage"] = {
        cat = "Mage",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ein kleiner Funke für dich, {ziel}.",
                "Feuerschlag - wärmt dir die Wangen!",
                "Heiß und schnell, genau mein Stil.",
            },
            En = {
                "A little spark for you, {ziel}.",
                "Fire blast - warms your cheeks!",
                "Hot and fast, exactly my style.",
            },
        },
    },
    ["Frostblitz@Mage"] = {
        cat = "Mage",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Eisiger Gruß, {ziel} - stell dich frostig!",
                "Frostblitz - der Frost frisst sich in die Knochen.",
                "Ich frier dir die Füße weg!",
            },
            En = {
                "Icy greetings, {ziel} - stay frosty!",
                "Frostbolt - the frost gnaws into your bones.",
                "I freeze your feet off!",
            },
        },
    },
    ["Frostnova@Mage"] = {
        cat = "Mage",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "FROSTNOVA! Steht still, meine Herrschaften!",
                "Eis explodiert - und ihr friert fest!",
                "Zurückbleiben - mein Frost hält euch am Boden.",
            },
            En = {
                "FROST NOVA! Stand still, my dears!",
                "Ice explodes - and you freeze in place!",
                "Stay back - my frost holds you to the ground.",
            },
        },
    },
    ["Frostrüstung@Mage"] = {
        cat = "Mage",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Eispanzer um mich - komm nur näher.",
                "Frostrüstung - wer mich schlägt, friert.",
                "Eine kalte Haut schützt gut.",
            },
            En = {
                "Ice armor around me - just come closer.",
                "Frost armor - whoever hits me freezes.",
                "A cold skin protects well.",
            },
        },
    },
    ["Magie dämpfen@Mage"] = {
        cat = "Mage",
        chance = 45,
        selfCast = false,
        messages = {
            De = {
                "Deine Magie wird leiser, {ziel} - dämpfen!",
                "Stille deine Zauber, es nützt nichts.",
                "Ich dämpfe deine Kraft auf Sparflamme.",
            },
            En = {
                "Your magic gets quieter, {ziel} - dampened!",
                "Silence your spells, it's no use.",
                "I dampen your power to simmer.",
            },
        },
    },
    ["Verwandlung@Mage"] = {
        cat = "Mage",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Simsalabim - und du bist ein Schaf, {ziel}!",
                "Mal sehen, wie dir Wolle steht!",
                "Määäh - das war kein Fluch, das war ein Upgrade!",
            },
            En = {
                "Simsalabim - and you are a sheep, {ziel}!",
                "Let's see how wool suits you!",
                "Baaah - dat was no curse, dat was an upgrade!",
            },
        },
    },
    ["Wasser herbeizaubern@Mage"] = {
        cat = "Mage",
        chance = 5,
        selfCast = true,
        messages = {
            De = {
                "Wasser, frisch aus dem Nichts.",
                "Für den Durst - selbstgezaubert, selbst getrunken.",
                "Ein kühles Getränk für die Reise.",
            },
            En = {
                "Water, fresh from the void.",
                "For the thirst - self-conjured, self-drunk.",
                "A cool drink for the road.",
            },
        },
    },
    ------------------------------------------------------------------
    -- PALADIN (23): UNTOTER (408 - auf WoW Forever die einzige
    -- Moeglichkeit, Paladin zu spielen). Kaempft "fuer die
    -- Verlassenen!"/"fuer Sylvanas!", nutzt aber EBENSO DAS LICHT
    -- (409): die Licht-Thematik bleibt, nur die Fraktion wechselt.
    ------------------------------------------------------------------

    ["Erlösung@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 60,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Das Licht ruft dich zurück, {ziel} - für die Verlassenen!",
                "Steh auf, {ziel}. Sylvanas braucht dich noch.",
                "Noch ist deine Zeit nicht gekommen - kehre zurück!",
            },
            En = {
                "The Light calls you back, {ziel} - for the Forsaken!",
                "Rise, {ziel}. Sylvanas still needs you.",
                "Your time has not come yet - return!",
            },
        },
    },
    ["Exorzismus@Paladin"] = {
        cat = "Paladin",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Das Licht vertreibt dich, Kreatur!",
                "Exorzismus - weiche, Unhold, aus dem Schatten!",
                "Brenne unter heiligem Licht, {ziel}!",
            },
            En = {
                "The Light casts you out, creature!",
                "Exorcism - begone, fiend, from the shadows!",
                "Burn under holy Light, {ziel}!",
            },
        },
    },
    ["Göttlicher Schutz@Paladin"] = {
        cat = "Paladin",
        chance = 95,
        selfCast = true,
        messages = {
            De = {
                "Das Licht umhüllt meine kalten Knochen!",
                "Göttlicher Schutz - euer Hass prallt ab!",
                "Rührt mich nicht an, solange das Licht mich hält.",
            },
            En = {
                "The Light wraps my cold bones!",
                "Divine protection - your hatred bounces off!",
                "Do not touch me while the Light holds me.",
            },
        },
    },
    ["Hammer der Gerechtigkeit@Paladin"] = {
        cat = "Paladin",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Gerechtigkeit trifft dich - und wie, {ziel}!",
                "Der Hammer der Verlassenen schmettert dich nieder!",
                "Bewege dich nicht - das Licht hat entschieden!",
            },
            En = {
                "Justice strikes you - hard, {ziel}!",
                "The hammer of the Forsaken smashes you down!",
                "Do not move - the Light has decided!",
            },
        },
    },
    ["Handauflegung@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 95,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Meine Hand auf dich, {ziel} - das Licht heilt dich ganz!",
                "Für die Verlassenen - stirb nicht, {ziel}!",
                "Ich lege meine Hand auf dich. Kein Sterben heute!",
            },
            En = {
                "My hand upon you, {ziel} - the Light heals you whole!",
                "For the Forsaken - do not die, {ziel}!",
                "I lay my hand on you. No dying today!",
            },
        },
    },
    ["Heiliges Licht@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 15,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Heiliges Licht auf dich, {ziel} - für Sylvanas!",
                "Das Licht kennt keine Toten, nur Kämpfer - heil, {ziel}!",
                "Heiliger Glanz über deinen Wunden, {ziel}.",
            },
            En = {
                "Holy Light upon you, {ziel} - for Sylvanas!",
                "The Light knows no dead, only fighters - heal, {ziel}!",
                "Holy radiance over your wounds, {ziel}.",
            },
        },
    },
    ["Heiliger Stoß@Paladin"] = {
        cat = "Paladin",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Heiliger Stoß - gesegnet und geschärft!",
                "Der Lichtstoß trifft dich, {ziel}!",
                "Meine Klinge leuchtet - dein Ende auch!",
            },
            En = {
                "Holy strike - blessed and sharpened!",
                "The strike of Light hits you, {ziel}!",
                "My blade glows - your end too!",
            },
        },
    },
    ["Läutern@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 15,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Sei geläutert, {ziel} - kein Gift hält dich.",
                "Das Licht wäscht dich rein, {ziel}.",
                "Krankheit und Fäulnis weichen von dir!",
            },
            En = {
                "Be purged, {ziel} - no poison holds you.",
                "The Light washes you clean, {ziel}.",
                "Sickness and rot leave you!",
            },
        },
    },
    ["Lichtblitz@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 5,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Ein Lichtblitz für dich, {ziel}.",
                "Schnelles Licht, schnelle Heilung - hält dich auf den Beinen!",
                "Kleiner Funke, große Wirkung, {ziel}.",
            },
            En = {
                "A flash of Light for you, {ziel}.",
                "Quick Light, quick healing - keeps you on your feet!",
                "Small spark, big effect, {ziel}.",
            },
        },
    },
    ["Richturteil@Paladin"] = {
        cat = "Paladin",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Das Richturteil ist gesprochen: Schuldig, {ziel}!",
                "Das Licht richtet dich, {ziel} - die Verlassenen vollstrecken!",
                "Deine Taten finden ihr Ende - jetzt!",
            },
            En = {
                "The verdict is spoken: guilty, {ziel}!",
                "The Light judges you, {ziel} - the Forsaken execute!",
                "Your deeds end here - now!",
            },
        },
    },
    ["Segen der Freiheit@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 15,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Segen der Freiheit - lauf, {ziel}, nichts hält dich!",
                "Keine Fessel hält dich, {ziel} - das Licht befreit dich!",
                "Freiheit für dich, {ziel} - für Sylvanas!",
            },
            En = {
                "Blessing of freedom - run, {ziel}, nothing holds you!",
                "No shackle holds you, {ziel} - the Light frees you!",
                "Freedom for you, {ziel} - for Sylvanas!",
            },
        },
    },
    ["Segen der Könige@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 40,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Der Segen der Könige sei mit dir, {ziel}.",
                "Trag ihn mit Stolz, {ziel} - wie die Verlassenen!",
                "Gesegnet sei, wer für die Horde kämpft!",
            },
            En = {
                "The blessing of kings be with you, {ziel}.",
                "Carry it with pride, {ziel} - like the Forsaken!",
                "Blessed be who fights for the Horde!",
            },
        },
    },
    ["Segen der Macht@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 40,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Segen der Macht - schlag zu, {ziel}!",
                "Das Licht stärkt deinen Arm, {ziel}!",
                "Möge deine Wucht die Feinde erschüttern!",
            },
            En = {
                "Blessing of might - strike hard, {ziel}!",
                "The Light strengthens your arm, {ziel}!",
                "May your force shake the enemies!",
            },
        },
    },
    ["Segen der Rettung@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 65,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Segen der Rettung auf dich - die Monster vergessen dich!",
                "Tritt zurück, {ziel}, das Licht lenkt die Blicke weg.",
                "Unsichtbar für ihren Zorn, {ziel} - geschützt!",
            },
            En = {
                "Blessing of salvation upon you - the monsters forget you!",
                "Step back, {ziel}, the Light turns their gazes away.",
                "Invisible to their wrath, {ziel} - protected!",
            },
        },
    },
    ["Segen des Schutzes@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 65,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Segen des Schutzes - kein Stahl trifft dich, {ziel}!",
                "Das Licht ist dein Schild, {ziel}!",
                "Geschützt für die Verlassenen - weiche zurück!",
            },
            En = {
                "Blessing of protection - no steel touches you, {ziel}!",
                "The Light is your shield, {ziel}!",
                "Protected for the Forsaken - fall back!",
            },
        },
    },
    ["Segen der Weisheit@Paladin"] = {
        cat = "Paladin",
        preferTarget = true,
        chance = 40,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Segen der Weisheit - dein Geist ist ein Brunnen, {ziel}.",
                "Das Licht fließt durch dein Denken!",
                "Weisheit für dich - nutze sie für die Horde!",
            },
            En = {
                "Blessing of wisdom - your mind is a well, {ziel}.",
                "The Light flows through your thoughts!",
                "Wisdom for you - use it for the Horde!",
            },
        },
    },
    ["Siegel des Gerechtigkeit@Paladin"] = {
        cat = "Paladin",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Mein Siegel strahlt - Gerechtigkeit für die Verlassenen!",
                "Gesiegelt mit heiligem Licht - bereite dich vor!",
                "Das Siegel brennt auf meiner Klinge!",
            },
            En = {
                "My seal shines - justice for the Forsaken!",
                "Sealed with holy Light - prepare yourself!",
                "The seal burns upon my blade!",
            },
        },
    },
    ["Siegel des Furors@Paladin"] = {
        cat = "Paladin",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Siegel des Furors - mein Zorn ist gerecht!",
                "Heiliger Zorn auf meine Klinge - für Sylvanas!",
                "Das Siegel glüht - fürchte mich!",
            },
            En = {
                "Seal of fury - my wrath is righteous!",
                "Holy wrath upon my blade - for Sylvanas!",
                "The seal glows - fear me!",
            },
        },
    },
    ["Siegel des Kreuzfahrers@Paladin"] = {
        cat = "Paladin",
        chance = 5,
        selfCast = true,
        messages = {
            De = {
                "Siegel des Kreuzfahrers - die Verlassenen marschieren!",
                "Ich trage das Licht in diesen Krieg!",
                "Gesegnete Klinge, gesegneter Kreuzzug!",
            },
            En = {
                "Seal of the crusader - the Forsaken march!",
                "I carry the Light into this war!",
                "Blessed blade, blessed crusade!",
            },
        },
    },
    ["Siegel der Rechtschaffenheit@Paladin"] = {
        cat = "Paladin",
        chance = 5,
        selfCast = true,
        messages = {
            De = {
                "Siegel der Rechtschaffenheit - meine Sache ist gerecht!",
                "Das Licht prüft mich und findet keinen Makel.",
                "Rechtschaffen bis in den Tod - und darüber hinaus!",
            },
            En = {
                "Seal of righteousness - my cause is just!",
                "The Light examines me and finds no flaw.",
                "Righteous until death - and beyond!",
            },
        },
    },
    ["Weihe@Paladin"] = {
        cat = "Paladin",
        chance = 10,
        selfCast = true,
        messages = {
            De = {
                "WEIHE! Geweihter Boden - betretet ihn auf eigene Gefahr!",
                "Das Licht segnet diesen Flecken Erde - und verbrennt euch darauf!",
                "Meine Weihe ist ein Friedhof für Feinde!",
            },
            En = {
                "CONSECRATION! Hallowed ground - enter at your own peril!",
                "The Light blesses this patch of earth - and burns you on it!",
                "My consecration is a graveyard for foes!",
            },
        },
    },
    ["Untote vertreiben@Paladin"] = {
        cat = "Paladin",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Das Licht vertreibt dich, untotes Ding - ich kenne dein Los!",
                "Erbarme dich... nein. Verbrenne, Kreatur!",
                "Ironie des Schicksals: Ein Untoter vertreibt Untote!",
            },
            En = {
                "The Light expels you, undead thing - I know your fate!",
                "Have mercy... no. Burn, creature!",
                "Irony of fate: an undead banishing the undead!",
            },
        },
    },
    ["Zorn der Gerechtigkeit@Paladin"] = {
        cat = "Paladin",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "ZORN DER GERECHTIGKEIT - für die Verlassenen!",
                "Mein Zorn ist heilig und mein Hass gerecht!",
                "Für Sylvanas - zittert, Feinde des Lichts!",
            },
            En = {
                "WRATH OF JUSTICE - for the Forsaken!",
                "My wrath is holy and my hatred just!",
                "For Sylvanas - tremble, enemies of the Light!",
            },
        },
    },
    ------------------------------------------------------------------
    -- PRIESTER (23): generischer Horde-Flavor; Heilsätze rufen die
    -- Geister/die Ahnen, Schattensätze sind dunkler Untoten-Ton.
    ------------------------------------------------------------------

    ["Auferstehung@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 60,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Die Geister geben dich zurück - auf, {ziel}!",
                "Die Ahnen haben noch Pläne mit dir, {ziel}.",
                "Dein Weg endet nicht hier - steh auf!",
            },
            En = {
                "The spirits give you back - rise, {ziel}!",
                "The ancestors still have plans for you, {ziel}.",
                "Your path does not end here - get up!",
            },
        },
    },
    ["Blitzheilung@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 15,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Schnelle Heilung, {ziel} - bleib bei uns!",
                "Die Geister eilen dir zu, {ziel}!",
                "Ein Blitz, und deine Wunde schließt sich!",
            },
            En = {
                "Quick healing, {ziel} - stay with us!",
                "The spirits hurry to you, {ziel}!",
                "One flash, and your wound closes!",
            },
        },
    },
    ["Erneuerung@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 5,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Erneuerung über dir, {ziel} - heil leise weiter.",
                "Die Geister lecken deine Wunden, {ziel}.",
                "Grünes Leben durchströmt dich!",
            },
            En = {
                "Renewal upon you, {ziel} - heal on quietly.",
                "The spirits lick your wounds, {ziel}.",
                "Green life flows through you!",
            },
        },
    },
    ["Furchtzauberschutz@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 45,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Keine Furcht soll dich packen, {ziel}!",
                "Furchtzauberschutz - dein Geist bleibt stahlhart!",
                "Die Schatten mögen rascheln - du bleibst ruhig, {ziel}.",
            },
            En = {
                "No fear shall seize you, {ziel}!",
                "Fear ward - your mind stays steel-hard!",
                "The shadows may rustle - you stay calm, {ziel}.",
            },
        },
    },
    ["Gedankenbesänftigung@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 35,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Schlaf, {ziel} - dein Zorn ist müde.",
                "Deine Gedanken werden weich wie Moos, {ziel}.",
                "Besänftige dich - das hier tut nicht weh.",
            },
            En = {
                "Sleep, {ziel} - your wrath is tired.",
                "Your thoughts grow soft as moss, {ziel}.",
                "Soothe yourself - this won't hurt.",
            },
        },
    },
    ["Gedankenschlag@Priest"] = {
        cat = "Priest",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Mein Gedanke trifft dich wie ein Speer, {ziel}!",
                "Der Schatten denkt für dich - und gegen dich!",
                "Ein Schlag in deinen Geist - schön ächzen!",
            },
            En = {
                "My thought strikes you like a spear, {ziel}!",
                "The shadow thinks for you - and against you!",
                "A blow into your mind - groan nicely!",
            },
        },
    },
    ["Geringes Heilen@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Kleine Wunde, kleine Heilung, {ziel}.",
                "Die Geister flicken dich, {ziel}!",
                "Ein Segen leicht wie Federwind!",
            },
            En = {
                "Small wound, small healing, {ziel}.",
                "The spirits patch you up, {ziel}!",
                "A blessing light as featherwind!",
            },
        },
    },
    ["Großes Heilen@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Große Heilung - atme tief, {ziel}, der Schatten weicht!",
                "Alle Geister walzen über dich, {ziel}!",
                "Das ist teuer, also stirb nicht, {ziel}!",
            },
            En = {
                "Great healing - breathe deep, {ziel}, the shadow recedes!",
                "All the spirits roll over you, {ziel}!",
                "This one is expensive, so don't die, {ziel}!",
            },
        },
    },
    ["Göttliche Pein@Priest"] = {
        cat = "Priest",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Göttliche Pein - schmeck den Schatten, {ziel}!",
                "Selbst mein Mitgefühl tut weh!",
                "Pein für dich - und Genugtuung für mich!",
            },
            En = {
                "Divine pain - taste the shadow, {ziel}!",
                "Even my sympathy hurts!",
                "Pain for you - and satisfaction for me!",
            },
        },
    },
    ["Heilen@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Sei geheilt, {ziel} - die Geister wallen in dir!",
                "Die Wunde schließt sich, {ziel}. Weiterkämpfen!",
                "Heilung fließt - der Horde wird geholfen!",
            },
            En = {
                "Be healed, {ziel} - the spirits surge in you!",
                "The wound closes, {ziel}. Keep fighting!",
                "Healing flows - the Horde gets help!",
            },
        },
    },
    ["Heiliges Feuer@Priest"] = {
        cat = "Priest",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Heiliges Feuer - verbrenn im Licht, {ziel}!",
                "Diese Flamme reinigt - und wie sie juckt!",
                "Asche zu Asche, {ziel}!",
            },
            En = {
                "Holy fire - burn in the Light, {ziel}!",
                "This flame purifies - and how it itches!",
                "Ashes to ashes, {ziel}!",
            },
        },
    },
    ["Inneres Feuer@Priest"] = {
        cat = "Priest",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "Inneres Feuer - meine Haut ist gestählt!",
                "Ein Feuer brennt in mir - sichtbar für Kenner.",
                "Wer mich schlägt, verbrennt sich!",
            },
            En = {
                "Inner fire - my skin is steeled!",
                "A fire burns within me - visible to those who know.",
                "Whoever hits me burns themselves!",
            },
        },
    },
    ["Krankheit heilen@Priest"] = { -- Klassen-Suffix (Engine 2.9.4+): gleicher Zaubername wie der Schamanen-Set, eigene Priester-Stimme
        cat = "Priest",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Die Krankheit weicht, {ziel} - gesund durch die Schlacht!",
                "Kein Fieber hält dich, {ziel}!",
                "Genesung für dich - die Geister befehlen es!",
            },
            En = {
                "The sickness yields, {ziel} - healthy through the battle!",
                "No fever holds you, {ziel}!",
                "Recovery for you - the spirits command it!",
            },
        },
    },
    ["Machtwort: Schild@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 25,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Machtwort: SCHILD - {ziel}, hinter diese Barriere!",
                "Ein Schild aus Willen und Schatten, {ziel}!",
                "Der Schatten fängt die Schläge für dich, {ziel}!",
            },
            En = {
                "Power word: SHIELD - {ziel}, behind this barrier!",
                "A shield of will and shadow, {ziel}!",
                "The shadow catches the blows for you, {ziel}!",
            },
        },
    },
    ["Machtwort: Seelenstärke@Priest"] = {
        cat = "Priest",
        preferTarget = true,
        chance = 45,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Seelenstärke für dich, {ziel} - trag's mit Stolz!",
                "Deine Seele ist Eisen, {ziel}!",
                "Ausdauer gegen die Müdigkeit - willkommen, {ziel}!",
            },
            En = {
                "Fortitude for you, {ziel} - carry it with pride!",
                "Your soul is iron, {ziel}!",
                "Stamina against weariness - welcome, {ziel}!",
            },
        },
    },
    ["Magiebannung@Priest"] = { -- Dispel: Freund/Feind automatisch getrennt (Engine 2.9.5+ DualMode, messagesEnemy)
        cat = "Priest",
        preferTarget = true,
        chance = 15,
        selfCast = false,
        messages = {
            De = {
                "Dein Fluch löst sich in Rauch auf, {ziel}!",
                "Die Geister waschen dich rein, {ziel}.",
                "Weg mit dem Dreck auf deiner Seele, {ziel}!",
            },
            En = {
                "Your curse dissolves into smoke, {ziel}!",
                "The spirits wash you clean, {ziel}.",
                "Away with the dirt on your soul, {ziel}!",
            },
        },
        messagesEnemy = {
            De = {
                "Deine Magie war nie stark genug, {ziel}!",
                "Ich nehm dir das Zeug einfach wieder ab!",
                "Zauber gepfändet - danke für die Spende!",
            },
            En = {
                "Your magic was never strong enough, {ziel}!",
                "I simply take that stuff away from you!",
                "Spell seized - thanks for the donation!",
            },
        },
    },
    ["Psychischer Schrei@Priest"] = {
        cat = "Priest",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "SCHREI! Seht, was in meinem Kopf wohnt!",
                "Flieht - mein Schrei ist euer Albtraum!",
                "Ihre Gedanken krümmen sich vor Angst!",
            },
            En = {
                "SHRIEK! Behold what lives in my head!",
                "Flee - my scream is your nightmare!",
                "Their thoughts cringe in fear!",
            },
        },
    },
    ["Schattenwort: Schmerz@Priest"] = {
        cat = "Priest",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Schattenwort: SCHMERZ. Leide, {ziel}!",
                "Der Schmerz setzt sich in deinen Knochen fest!",
                "Dunkle Silben - dunkleres Leid, {ziel}!",
            },
            En = {
                "Shadow word: PAIN. Suffer, {ziel}!",
                "The pain settles in your bones!",
                "Dark syllables - darker suffering, {ziel}!",
            },
        },
    },
    ["Untote fesseln@Priest"] = {
        cat = "Priest",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Die Schatten fesseln euch, ihr wandelnden Leichen!",
                "Still jetzt, ihr Knochenhaufen!",
                "Ich kenne euer Jammern - und ihr kennt meine Geduld!",
            },
            En = {
                "The shadows bind you, you walking corpses!",
                "Quiet now, you piles of bones!",
                "I know your whining - and you know my patience!",
            },
        },
    },
    ["Verblassen@Priest"] = {
        cat = "Priest",
        chance = 60,
        selfCast = true,
        messages = {
            De = {
                "Ich verbinde mich mit den Schatten - sucht mich ruhig!",
                "Verblassen - eure Augen rutschen über mich hinweg.",
                "Ein Wispern im Dunkel, mehr nicht.",
            },
            En = {
                "I merge with the shadows - go ahead, search for me!",
                "Fade - your eyes slide right over me.",
                "A whisper in the dark, nothing more.",
            },
        },
    },
    ["Verschlingende Seuche@Priest"] = {
        cat = "Priest",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Verschlingende Seuche - sie isst dich von innen, {ziel}!",
                "Meine Krankheit nährt sich von dir!",
                "Fäulnis für dich, Kraft für mich!",
            },
            En = {
                "Devouring plague - it eats you from within, {ziel}!",
                "My sickness feeds on you!",
                "Rot for you, power for me!",
            },
        },
    },
    ["Verzweifeltes Gebet@Priest"] = {
        cat = "Priest",
        chance = 60,
        selfCast = true,
        messages = {
            De = {
                "Verzweifeltes Gebet - GEISTER, HELFET MIR JETZT!",
                "Ahnen, lasst mich nicht fallen!",
                "Wenn ihr mich je gehört habt - es ist JETZT so weit!",
            },
            En = {
                "Desperate prayer - SPIRITS, HELP ME NOW!",
                "Ancestors, do not let me fall!",
                "If you ever heard me - NOW is the time!",
            },
        },
    },
    ["Züchtigung@Priest"] = {
        cat = "Priest",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Züchtigung - das war für dein Benehmen, {ziel}!",
                "Erziehung schlägt von hier bis Undercity!",
                "Noch einer - bis du artig bist!",
            },
            En = {
                "Smite - that was for your manners, {ziel}!",
                "Upbringing beats from here to Undercity!",
                "One more - until you behave!",
            },
        },
    },
    ------------------------------------------------------------------
    -- SCHAMANE (23): Elemente und Ahnen - die klassische Horde-Stimme,
    -- Orgrimmar und die Geister rufen.
    ------------------------------------------------------------------

    ["Astraler Rückruf@Shaman"] = {
        cat = "Shaman",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "Die Geister tragen mich nach Hause!",
                "Astraler Rückruf - danke, Ahnen!",
                "Meine Seele eilt voraus - der Körper folgt.",
            },
            En = {
                "The spirits carry me home!",
                "Astral recall - thank you, ancestors!",
                "My soul hurries ahead - the body follows.",
            },
        },
    },
    ["Blitzschlag@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Der Himmel zürnt dir, {ziel} - BLITZSCHLAG!",
                "Die Luft erzittert - der Donner gehört mir!",
                "Nennt mich Erzürner der Wolken, {ziel}!",
            },
            En = {
                "The sky rages at you, {ziel} - LIGHTNING BOLT!",
                "The air trembles - the thunder belongs to me!",
                "Call me the rouser of clouds, {ziel}!",
            },
        },
    },
    ["Blitzschlagschild@Shaman"] = {
        cat = "Shaman",
        chance = 25,
        selfCast = true,
        messages = {
            De = {
                "Blitzschlagschild - wer mich schlägt, wird erschlagen!",
                "Der Sturm umgibt mich wie eine Rüstung!",
                "Funken um mich - greif mich ruhig an!",
            },
            En = {
                "Lightning shield - whoever strikes me gets struck!",
                "The storm surrounds me like armor!",
                "Sparks around me - go ahead, touch me!",
            },
        },
    },
    ["Erdschock@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "ERDSCHOCK - die Erde brüllt, {ziel}!",
                "Der Boden unter dir gehorcht mir!",
                "Steine und Donner - ein Gruß von unten!",
            },
            En = {
                "EARTH SHOCK - the earth roars, {ziel}!",
                "The ground beneath you obeys me!",
                "Stones and thunder - greetings from below!",
            },
        },
    },
    ["Fernsicht@Shaman"] = {
        cat = "Shaman",
        chance = 60,
        selfCast = true,
        messages = {
            De = {
                "Meine Augen wandern mit dem Wind.",
                "Die Geister zeigen mir, was fern geschieht.",
                "Ich schaue über Berge und Flüsse hinweg.",
            },
            En = {
                "My eyes wander with the wind.",
                "The spirits show me what happens afar.",
                "I look across mountains and rivers.",
            },
        },
    },
    ["Flammenschock@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "FLAMMENSCHOCK - der Zorn des Feuers, {ziel}!",
                "Verbrenn im Geist der Flamme!",
                "Heiße Luft, heißerer Zorn!",
            },
            En = {
                "FLAME SHOCK - the wrath of fire, {ziel}!",
                "Burn in the spirit of the flame!",
                "Hot air, hotter wrath!",
            },
        },
    },
    ["Frostschock@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "FROSTSCHOCK - frier fest, {ziel}!",
                "Eisiger Atem des Winters für dich!",
                "Kalt erwischt - läufst nirgendwohin!",
            },
            En = {
                "FROST SHOCK - freeze in place, {ziel}!",
                "Icy breath of winter for you!",
                "Caught cold - you go nowhere!",
            },
        },
    },
    ["Geisterwolf@Shaman"] = {
        cat = "Shaman",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Geisterwolf - lauft, meine Beine!",
                "Ich laufe mit den Geistern der Ebene!",
                "Auf vier Pfoten durch die Prärie!",
            },
            En = {
                "Ghost wolf - run, my legs!",
                "I run with the spirits of the plain!",
                "On four paws across the prairie!",
            },
        },
    },
    ["Geist der Ahnen@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 60,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Der Geist der Ahnen wacht über dich, {ziel}!",
                "Ihr Schutz ist dir gewiss, {ziel}.",
                "Die Alten segnen deinen Weg!",
            },
            En = {
                "The ancestral spirit watches over you, {ziel}!",
                "Their protection is yours, {ziel}.",
                "The elders bless your path!",
            },
        },
    },
    ["Geringe Welle der Heilung@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Kleine Welle der Heilung - sie trägt dich, {ziel}!",
                "Wasser der Geister fließt durch dich!",
                "Erste Hilfe aus den Strömen, {ziel}!",
            },
            En = {
                "Lesser healing wave - it carries you, {ziel}!",
                "Water of the spirits flows through you!",
                "First aid from the streams, {ziel}!",
            },
        },
    },
    ["Krankheit heilen@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Die Krankheit weicht - das Wasser wäscht dich rein, {ziel}!",
                "Geister, nehmt das Fieber von {ziel}!",
                "Gesundung durch die Wellen des Lebens!",
            },
            En = {
                "The sickness yields - the water washes you clean, {ziel}!",
                "Spirits, take the fever from {ziel}!",
                "Healing through the waves of life!",
            },
        },
    },
    ["Kettenblitzschlag@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "KETTENBLITZ - händehalten, ihr Feinde!",
                "Der Blitz springt weiter - wer noch stehen will, soll rennen!",
                "Ein Sturm für alle, {ziel}!",
            },
            En = {
                "CHAIN LIGHTNING - hold hands, you enemies!",
                "The lightning jumps on - whoever wants to keep standing, run!",
                "A storm for everyone, {ziel}!",
            },
        },
    },
    ["Reinigen@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Dein Gift gehört der Vergangenheit an, {ziel}!",
                "Die Geister reinigen dich - auch gegen deinen Willen!",
                "Fort mit dem Gifthauch, {ziel}!",
            },
            En = {
                "Your poison belongs to the past, {ziel}!",
                "The spirits cleanse you - even against your will!",
                "Away with the venom breath, {ziel}!",
            },
        },
    },
    ["Ruf der Elemente@Shaman"] = {
        cat = "Shaman",
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Ich rufe die Elemente - mir zu Hilfe!",
                "Wasser, Erde, Feuer, Luft - WACHET AUF!",
                "Die Mächte der Wildnis antworten!",
            },
            En = {
                "I call the elements - to my aid!",
                "Water, earth, fire, air - AWAKEN!",
                "The powers of the wilderness answer!",
            },
        },
    },
    ["Welle der Heilung@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Welle der Heilung über dich, {ziel}!",
                "Die Ströme des Lebens spülen dich sauber, {ziel}!",
                "Tiefe Heilung aus der Quelle der Geister!",
            },
            En = {
                "Healing wave upon you, {ziel}!",
                "The streams of life wash you clean, {ziel}!",
                "Deep healing from the spring of the spirits!",
            },
        },
    },
    ["Vergiftung heilen@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Das Gift verlässt deinen Körper, {ziel}!",
                "Kräuter und Wasser - Gift hat keine Chance, {ziel}!",
                "Die Geister ziehen das Gift aus deinen Adern!",
            },
            En = {
                "The poison leaves your body, {ziel}!",
                "Herbs and water - poison stands no chance, {ziel}!",
                "The spirits draw the venom from your veins!",
            },
        },
    },
    ["Waffe des Felsbeißers@Shaman"] = {
        cat = "Shaman",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "Waffe des Felsbeißers - Felsen zerbissen!",
                "Die Erde leiht meiner Wucht ihren Biss!",
                "Stein auf Stahl - gute Kombination!",
            },
            En = {
                "Rockbiter weapon - rocks bitten through!",
                "The earth lends its bite to my force!",
                "Stone on steel - good combination!",
            },
        },
    },
    ["Waffe der Flammenzunge@Shaman"] = {
        cat = "Shaman",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "Waffe der Flammenzunge - meine Klinge leckt Feuer!",
                "Feuer umspült die Schneide - bereite dich vor!",
                "Der Atem des Feuers liegt auf meinem Stahl!",
            },
            En = {
                "Flametongue weapon - my blade licks fire!",
                "Fire washes the edge - prepare yourself!",
                "The breath of fire rests on my steel!",
            },
        },
    },
    ["Waffe des Windzorns@Shaman"] = {
        cat = "Shaman",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "Waffe des Windzorns - der Sturm schlägt zu!",
                "Der Wind trägt mein Beil schneller, als ihr schaut!",
                "Zornig wie ein Wirbelwind!",
            },
            En = {
                "Windfury weapon - the storm strikes!",
                "The wind carries my axe faster than you can look!",
                "Furious as a whirlwind!",
            },
        },
    },
    ["Waffe des Frostbrands@Shaman"] = {
        cat = "Shaman",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "Waffe des Frostbrands - meine Klinge ist eiskalt!",
                "Winter haftet auf meiner Schneide!",
                "Eisiger Schnitt - wärmt euch am eigenen Feuer!",
            },
            En = {
                "Frostbrand weapon - my blade is ice cold!",
                "Winter clings to my edge!",
                "Icy cut - warm yourselves at your own fire!",
            },
        },
    },
    ["Wasseratmung@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 10,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Wasseratmung für dich, {ziel} - die Fische grüßen!",
                "Atme das Wasser wie Luft, {ziel}!",
                "Die Geister schenken dir Kiemen - fast.",
            },
            En = {
                "Water breathing for you, {ziel} - the fish greet you!",
                "Breathe the water like air, {ziel}!",
                "The spirits grant you gills - almost.",
            },
        },
    },
    ["Wasserschild@Shaman"] = {
        cat = "Shaman",
        chance = 5,
        selfCast = true,
        messages = {
            De = {
                "Wasserschild - Tropfen für Tropfen Kraft!",
                "Die Quelle der Geister umgibt mich!",
                "Nass und geschützt - das Wasser ist mein Verbündeter!",
            },
            En = {
                "Water shield - power drop by drop!",
                "The spring of the spirits surrounds me!",
                "Wet and protected - the water is my ally!",
            },
        },
    },
    ["Wasserwandeln@Shaman"] = {
        cat = "Shaman",
        preferTarget = true,
        chance = 45,
        selfCast = false,
        mode = "friend",
        messages = {
            De = {
                "Wasserwandeln für dich, {ziel} - lauf über den See!",
                "Die Oberfläche trägt dich, {ziel} - kein Zweifel!",
                "Wie ein Wasserkäfer - nur größer!",
            },
            En = {
                "Water walking for you, {ziel} - run across the lake!",
                "The surface carries you, {ziel} - no doubt!",
                "Like a water beetle - just bigger!",
            },
        },
    },
    ------------------------------------------------------------------
    -- SCHURKE (19): Ork oder Troll (408) - rassenneutral, hinterhältig
    ------------------------------------------------------------------

    ["Ausweiden@Rogue"] = {
        cat = "Rogue",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Ausweiden - und rauben, was lose ist!",
                "Deine Taschen sind mir eine Freude, {ziel}!",
                "Schnitt, Griff, weg - Sekundenkunst!",
            },
            En = {
                "Eviscerate - and take whatever is loose!",
                "Your pockets are a joy to me, {ziel}!",
                "Cut, grab, gone - art of seconds!",
            },
        },
    },
    ["Blutung@Rogue"] = {
        cat = "Rogue",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Das wird schön bluten, {ziel}.",
                "Eine Wunde, die nicht schließt - mein Fachgebiet.",
                "Tropft ruhig nach - ich hab Zeit.",
            },
            En = {
                "Dat will bleed nicely, {ziel}.",
                "A wound that won't close - my specialty.",
                "Keep dripping - I have time.",
            },
        },
    },
    ["Entrinnen@Rogue"] = {
        cat = "Rogue",
        chance = 65,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Zu langsam - wieder!",
                "Knapp daneben - das war Absicht!",
                "Ich tanze um deine Klinge, {ziel}!",
            },
            En = {
                "Too slow - again!",
                "Just past it - dat was on purpose!",
                "I dance around your blade, {ziel}!",
            },
        },
    },
    ["Erdrosseln@Rogue"] = {
        cat = "Rogue",
        chance = 35,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Psst. Kein Wort mehr, {ziel}.",
                "Der Strick ist schneller als dein Ruf.",
                "Jetzt wird's still um dich!",
            },
            En = {
                "Shhh. No more words, {ziel}.",
                "The garrote is faster than your call.",
                "It gets quiet around you now!",
            },
        },
    },
    ["Fieser Trick@Rogue"] = {
        cat = "Rogue",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Sand in den Augen - unfair? Na und!",
                "Ein fieser Trick - aber ein wirksamer!",
                "Regeln sind was für Turniere, {ziel}.",
            },
            En = {
                "Sand in the eyes - unfair? So what!",
                "A dirty trick - but an effective one!",
                "Rules are for tournaments, {ziel}.",
            },
        },
    },
    ["Finsterer Stoß@Rogue"] = {
        cat = "Rogue",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Finsterer Stoß - aus dem Dunkel ins Fleisch!",
                "Der Schatten hat mich geschickt!",
                "Du hast mich nie gesehen kommen, {ziel}.",
            },
            En = {
                "Sinister strike - from the dark into the flesh!",
                "The shadow sent me!",
                "You never saw me coming, {ziel}.",
            },
        },
    },
    ["Finte@Rogue"] = {
        cat = "Rogue",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Links ist - rechts ist zu!",
                "Guckst du hier - treff ich dich dort!",
                "Eine Finte, und du stehst falsch!",
            },
            En = {
                "Left is - right is too!",
                "You look here - I hit you there!",
                "One feint, and you stand wrong!",
            },
        },
    },
    ["Hinterhalt@Rogue"] = {
        cat = "Rogue",
        chance = 35,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "HINTERHALT! Wer zuletzt lacht, stirbt zuerst!",
                "Aus dem Schatten, in den Rücken - so macht man das!",
                "Überraschung, {ziel} - die unangenehme Art!",
            },
            En = {
                "AMBUSH! He who laughs last dies first!",
                "Out of the shadow, into the back - dat's how it's done!",
                "Surprise, {ziel} - the unpleasant kind!",
            },
        },
    },
    ["Kopfnuss@Rogue"] = {
        cat = "Rogue",
        chance = 45,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Kopfnuss - gratis, mit freundlichen Grüßen!",
                "Das bringt deine Gedanken zum Schwirren, {ziel}!",
                "Bumms - und aus dem Traum!",
            },
            En = {
                "Head crack - free, with kind regards!",
                "Dat makes your thoughts buzz, {ziel}!",
                "Boom - and out of the dream!",
            },
        },
    },
    ["Meucheln@Rogue"] = {
        cat = "Rogue",
        chance = 10,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Meucheln - leise, schnell, endgültig.",
                "Dein letzter Gedanke sollte mir gelten, {ziel}.",
                "Ein Stich, mehr brauche ich nicht.",
            },
            En = {
                "Backstab - quiet, fast, final.",
                "Your last thought should be of me, {ziel}.",
                "One stab, I need no more.",
            },
        },
    },
    ["Riposte@Rogue"] = {
        cat = "Rogue",
        chance = 35,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Riposte - dein Stoß, mein Vergnügen!",
                "Ich geb's dir zurück - mit Zinsen!",
                "Danke für die Vorlage, {ziel}!",
            },
            En = {
                "Riposte - your thrust, my pleasure!",
                "I return it - with interest!",
                "Thanks for the template, {ziel}!",
            },
        },
    },
    ["Rüstung schwächen@Rogue"] = {
        cat = "Rogue",
        chance = 35,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Deine Rüstung hat jetzt Lüftung, {ziel}!",
                "Ich schwäche deinen Blechmantel - mit Stil!",
                "Öffnungen, wo vorher keine waren!",
            },
            En = {
                "Your armor has ventilation now, {ziel}!",
                "I weaken your tin coat - with style!",
                "Openings where there were none before!",
            },
        },
    },
    ["Scharfe Klinge@Rogue"] = {
        cat = "Rogue",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Scharfe Klinge, schärferer Verstand!",
                "Ich halte sie immer scharf - du merkst gleich warum.",
                "Rasiert sich damit? Besser als mit deinem!",
            },
            En = {
                "Sharp blade, sharper mind!",
                "I keep it sharp - you'll notice why right away.",
                "Do you shave with yours? Mine does better!",
            },
        },
    },
    ["Solarplexus@Rogue"] = {
        cat = "Rogue",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Solarplexus - und die Luft ist raus, {ziel}!",
                "Ein Hieb, und du faltest zusammen!",
                "Atmen ist ab jetzt für dich Luxus!",
            },
            En = {
                "Solar plexus - and the air is out, {ziel}!",
                "One blow, and you fold up!",
                "Breathing is a luxury for you now!",
            },
        },
    },
    ["Sprinten@Rogue"] = {
        cat = "Rogue",
        chance = 35,
        selfCast = true,
        messages = {
            De = {
                "SPRINT! Wer mich sieht, ist zu langsam!",
                "Füße, vergesst heute den Boden nicht!",
                "Ich bin weg, bevor du's aussprichst!",
            },
            En = {
                "SPRINT! Whoever sees me is too slow!",
                "Feet, don't forget the ground today!",
                "I'm gone before you finish the word!",
            },
        },
    },
    ["Tritt@Rogue"] = {
        cat = "Rogue",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Tritt! Sitzend geht die Welt besser, {ziel}!",
                "Ein Fuß voll Überzeugung!",
                "Setz dich - nein, SO setz dich!",
            },
            En = {
                "Kick! Sitting makes the world better, {ziel}!",
                "A foot full of conviction!",
                "Sit down - no, sit down LIKE THAT!",
            },
        },
    },
    ["Verstohlenheit@Rogue"] = {
        cat = "Rogue",
        chance = 90,
        selfCast = true,
        channel = "EMOTE",
        messages = {
            De = {
                ".. verschwindet in den Schatten ..",
                ".. tritt leise zurück, wo das Licht nicht hinkommt ..",
                ".. ist einfach nicht mehr da ..",
                ".. atmet so leise, dass man ihn nur ahnen kann ..",
            },
            En = {
                ".. disappears into the shadows ..",
                ".. steps softly back where the light does not reach ..",
                ".. is simply not there anymore ..",
                ".. breathes so quietly you can only suspect him ..",
            },
        },
    },
    ["Verschwinden@Rogue"] = {
        cat = "Rogue",
        chance = 25,
        selfCast = true,
        messages = {
            De = {
                "VERSCHWINDEN! Such mich, wenn du kannst!",
                "Eine Rauchwolke - und weg bin ich!",
                "Deine Augen können mich nicht mehr finden!",
            },
            En = {
                "VANISH! Search for me if you can!",
                "A puff of smoke - and I'm gone!",
                "Your eyes cannot find me anymore!",
            },
        },
    },
    ["Zerhäckseln@Rogue"] = {
        cat = "Rogue",
        chance = 25,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Zerhäckseln - für die Tierkammer danach!",
                "Fleisch für die Wölfe, {ziel}!",
                "Ein Schnitt hier, einer dort - Kunst!",
            },
            En = {
                "Hack and slash - for the beast pen afterwards!",
                "Meat for the wolves, {ziel}!",
                "One cut here, one there - art!",
            },
        },
    },
}
