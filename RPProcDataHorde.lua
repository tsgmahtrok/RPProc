--------------------------------------------------------------------------
-- RPProcDataHorde - HORDE seed sets for RPProc (data only, no logic)
--
-- 3.4.0 BASE FILES (12.12.2026): there are TWO base files now. This one
-- seeds HORDE characters (Orc/Troll/Undead flavor). The Alliance seed
-- lives in RPProcDataAlliance.lua. Which one a character uses is
-- decided by RPProcDB.base (per character, default alliance) via
-- /rpp base horde|alliance or the UI button.
--
-- Content rules (Kanon 406/408/409):
--   - slimmer than the Alliance seed: 3-4 lines per set and language
--   - Troll warrior flavor: "Mon!" slang (Darkspear)
--   - Warlock: demonic core like the Alliance lock, no Alliance flavor
--   - Paladin = UNDEAD (only option on WoW Forever): fights "fuer die
--     Verlassenen!"/"fuer Sylvanas!" but USES THE LIGHT (kept)
--   - Rogue/Mage: Orc or Troll, kept neutral
--   - everything else: generic Horde (Orc/Troll/Undead mix)
--
-- After the first start the database counts; changes to this file
-- only take effect via /rpp reseed (with /rpp base horde active).
--------------------------------------------------------------------------
RPProc_DataVersionHorde = "2026-12-12a" -- /run print(RPProc_DataVersionHorde) zum Pruefen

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

    ["Entfesselungskünstler@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Hä? Das war gar keine Falle.. oder?",
                "Ey, fast hätte mich das Ding erwischt!",
                "Nur die Ruhe - Expertensache.",
                "Siehst du? Kein Kratzer, Mon.",
            },
            En = {
                "Huh? That was no trap.. or was it?",
                "Hey, that thing almost got me!",
                "Stay calm - expert business.",
                "You see? Not a scratch, mon.",
            },
        },
    },

    ["Mineraliensuche@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Da, ich rieche Erz - die Erde spricht mit mir.",
                "Die Berge hüten ihre Schätze gut.",
                "Gold im Auge, Mon, Gold im Auge.",
                "Diese Ader gehört der Horde.",
            },
            En = {
                "There, I smell ore - the earth speaks to me.",
                "The mountains guard their treasures well.",
                "Gold in me eye, mon, gold in me eye.",
                "This vein belongs to the Horde.",
            },
        },
    },

    ["Kräutersuche@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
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

    ["Heureka!@General"] = {
        cat = "General",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Heureka, Mon! Das ist es!",
                "HA! Ich hab's gewusst!",
                "Sieh mal einer an.. wer hätte das gedacht.",
                "Die Ahnen haben mir geholfen, sonst wär's nicht gelungen.",
            },
            En = {
                "Eureka, mon! That be it!",
                "HA! I knew it!",
                "Well, look at that.. who would have guessed.",
                "The ancestors helped me, else it would have failed.",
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
                "Berserkerwut - jetzt wird's ernst, Mon!",
                "Mein Blut kocht. Wer stirbt zuerst?",
                "Raserei der Dunkelspeere!",
                "Jetzt greif ich schneller an, als du rennen kannst!",
            },
            En = {
                "Berserker rage - now it gets serious, mon!",
                "My blood boils. Who dies first?",
                "Fury of the Darkspear!",
                "Now I strike faster than you can run!",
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
                "Ein Schuss, ein Treffer - gut gezielt, Mon.",
                "Mein Pulver ist trocken, meine Hand ruhig.",
                "Sag den Ahnen schonmal Bescheid, {ziel}.",
                "Der Lauf ist heiß - komm her, wenn du dich traust.",
            },
            En = {
                "One shot, one hit - well aimed, mon.",
                "My powder is dry, my hand is steady.",
                "Tell your ancestors, {ziel}.",
                "The barrel is hot - come close if you dare.",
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
                "Fang, {ziel}!",
                "Wurfaxt fliegt - Kopf runter!",
                "Meine Hand ist schneller als dein Auge.",
                "Das bleibt stecken, versprochen.",
            },
            En = {
                "Catch, {ziel}!",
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
                "Oink Oink!",
                "Ey, {ziel}!",
                "Kommst du her!",
                "Willst du wohl?!",
                "Schau mich an, {ziel}!",
                "Dein Kopf, auf 'nem Spieß, {ziel}!",
                "Kopfnuss gefällig?",
                "Von dir will ich'n Stück, {ziel}!",
                "Du willst'n Stück von mir?!",
                "Wer hat noch nich', wer will nochma!",
            },
            En = {
                "Oink oink!",
                "Hey, {ziel}!",
                "Come over here!",
                "You want a piece of me?!",
                "Look at me, {ziel}!",
                "Your head, on a spike, {ziel}!",
                "Headbutt, anyone?",
                "I want a piece of you, {ziel}!",
                "You want a piece of me?!",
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
                "Aargh!",
                "Graah!",
                "TAZ'DINGO!",
            },
            En = {
                "Aargh!",
                "Graah!",
                "TAZ'DINGO!",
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
                "Jetzt knallt's!",
                "Fels und Stein!",
                "Na los, tanzen wir!",
            },
            En = {
                "Now it goes bang!",
                "Rock and stone!",
                "Come on, let's dance!",
            },
        },
    },
    ["Schildwall@Warrior"] = {
        cat = "Warrior",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "Ich werde nich' wanken!",
                "Ich werde nich' straucheln!",
                "Bis hier hin, un' nich' weiter!",
                "An mir kommst du nich' vorbei!",
                "Stahl und Stein!",
                "Wie Fels und Stein!",
                "Heute ist nich' der Tag!",
                "Ich bin die Wand, an der du zerschellst!",
            },
            En = {
                "I will not falter!",
                "I will not stumble!",
                "Up to here, and not one step further!",
                "You won't get past me!",
                "Steel and stone!",
                "Like rock and stone!",
                "Today is not the day!",
                "I am the wall you shatter against!",
            },
        },
    },
    ["Siegesrausch@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = true,
        messages = {
            De = {
                "Was hab'n wir denn hier?",
                "Nun zu dir!",
                "Und nun zu uns!",
                "Weiter geht's!",
            },
            En = {
                "What do we have here?",
                "Now it's your turn!",
                "And now, on with it!",
                "Keep it going!",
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
                "Nimm das, {ziel}!",
                "Ich halbier' dich, {ziel}!",
                "Fels und Stein!",
                "Dir zeig' ich's, {ziel}!",
                "Je'n heldenhafteren Stoß gesehen als den hier, {ziel}?",
            },
            En = {
                "Take that, {ziel}!",
                "I'll halve you, {ziel}!",
                "Rock and stone!",
                "I'll show you, {ziel}!",
                "Ever seen a more heroic thrust than this one, {ziel}?",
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
                "ZERSCHMETTERT! Wie altes Tongeschirr!",
                "Deine Knochen brechen wie trockne Zweige, {ziel}!",
            },
            En = {
                "Die!",
                "SHATTERED! Like old clay pots!",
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
                "Zu langsam, Mon!",
            },
            En = {
                "Just come over here!",
                "I'll take on all of you!",
                "Too slow, mon!",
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
                "Kein Entkommen vor der Axt der Dunkelspeere!",
                "Halloo Mon!",
            },
            En = {
                "TAZ'DINGO! Now it gets bloody, mon!",
                "Your heads will soon adorn our huts, mon!",
                "No escape from the axe of the Darkspear!",
                "Helloo mon!",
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
                "Stirb, {ziel}!",
                "Das's dein Ende, {ziel}!",
                "Sag den Ahnen, ich lasse schön grüßen.",
            },
            En = {
                "Die, {ziel}!",
                "This is your end, {ziel}!",
                "Tell the ancestors I send my regards.",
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
                "Au! Gib mir das!",
                "Her damit!",
                "Uh schick, kann ich ma' seh'n?",
                "Gib das her, du verletzt noch jemand!",
                "Zeig' ma' her, was hast du denn da, {ziel}?",
                "Zeig' ma' her, das Spielzeug.",
            },
            En = {
                "Ouch! Give me that!",
                "Hand it over!",
                "Ooh shiny, can I take a look?",
                "Give it here, you'll hurt someone!",
                "Show me, what have you got there, {ziel}?",
                "Let me see that little toy.",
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
                "Friss mein' Schild!",
                "Friss das!",
                "Nimm das!",
                "Auf die Zwölf!",
                "Voll reingelauf'n!",
                "Voll aufs Maul!",
                "Das gibt Kopfweh!",
                "Das gibt 'ne Beule!",
            },
            En = {
                "Eat my shield!",
                "Eat this!",
                "Take that!",
                "Right on the twelve!",
                "Ran straight into it!",
                "Full on the mouth!",
                "That'll give you a headache!",
                "That'll leave a bump!",
            },
        },
    },
    ["Demoralisierungsruf@Warrior"] = {
        cat = "Warrior",
        chance = 15,
        selfCast = true,
        messages = {
            De = {
                "Ist das schon alles?!",
                "Ich lache euch ins Gesicht, Mon!",
                "Kein Zoll breit zurück, Mon!",
                "Ich werde nicht weichen, Mon!",
                "Kraft und Ehre, Mon!",
            },
            En = {
                "Is that all you've got?!",
                "I laugh in your faces, mon!",
                "Not one inch back, mon!",
                "I will not yield, mon!",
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
                "Hast'e g'dacht!",
                "Hoo ya!",
                "Versuch's nochmal!",
                "So nich'!",
                "Kopfnuss!",
            },
            En = {
                "Hah!",
                "Nah!",
                "Hahah!",
                "You wish!",
                "Hoo ya!",
                "Try again!",
                "Not like that!",
                "Headbutt!",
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
                "Taz'dingo! De Dunkelspeere geben niemals auf!",
                "De Loa fordern euren Tod, Mon!",
                "Bwonsamdi wartet schon auf eure Seelen!",
            },
            En = {
                "TAZ'DINGO!",
                "Your voodoo is weak! Fight me!",
                "For the Darkspear, mon!",
                "Taz'dingo! De Darkspear never give up!",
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
                "Hier wird nich' gezaubert!",
                "Halt den Mund!",
                "Ich zauber dir gleich'n Ring um die Aug'n!",
                "Klappe zu!",
                "Ausgefuchtelt!",
                "Ausgezaubert!",
                "Ah, ah, ah!",
                "Friss mein' Schild!",
                "Haste g'dacht!",
                "Still!",
                "Bist du still!",
                "Ney, so nich'!",
                "Wirst du wohl!",
            },
            En = {
                "No spellcasting here!",
                "Shut your mouth!",
                "I'll give you a ring around the eyes in a moment!",
                "Trap shut!",
                "Outsmarted!",
                "Out-magicked!",
                "Ah, ah, ah!",
                "Eat my shield!",
                "You wish!",
                "Quiet!",
                "Are you quiet now!",
                "Nah, not like that!",
                "Will you behave!",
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
                "Zu langsam!",
                "Auf die Zwölf!",
                "Ich spalt' dir den Schädel!",
            },
            En = {
                "Hoo!",
                "Zap!",
                "Gotcha!",
                "Too slow!",
                "Right on the twelve!",
                "I'll split your skull!",
            },
        },
    },
    ["Drohruf@Warrior"] = {
        cat = "Warrior",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Wie wär's mit einem Lied?",
                "JETZT habt ihr mich wütend gemacht!",
                "Jetzt werd' ich aber langsam sauer!",
                "Ihr wollt euch mit MIR anlegen?!",
                "Hahahaa, so macht das Laune!",
                "Endlich, fast schon eine Herausforderung!",
                "Ich bin TOD! Ich bin VERDERBEN!",
                "Tod, Verderben, Fluch über euch!",
                "Ihr wollt mir ans Leder? Das ich nicht lache!",
            },
            En = {
                "How about a song?",
                "NOW you've made me angry!",
                "I'm slowly getting mad now!",
                "You want to mess with ME?!",
                "Hahahaa, now that's fun!",
                "Finally, almost a challenge!",
                "I am DEATH! I am DOOM!",
                "Death, doom, a curse upon you!",
                "You want a piece of me? As if I'd laugh!",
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
                "Das soll Rüstung sein?!",
                "Das sind ja mehr Löcher als Rüstung!",
                "Diese Fetzen nennst du Rüstung?!",
                "Ich zerleg' dich, Stück für Stück!",
            },
            En = {
                "The armor is weak, here..., and here!",
                "The armor is weak under the arms!",
                "The armor is weak at the neck!",
                "You call that armor?!",
                "That's more holes than armor!",
                "You call these rags armor?!",
                "I'll take you apart, piece by piece!",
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
                "Hier drüben schauen, {ziel} - nicht dorthin!",
                "Hey! Ich bin deine Beute, nicht die anderen!",
                "Ein kleiner Stich, damit du mich nicht vergisst.",
            },
            En = {
                "Look over here, {ziel} - not over there!",
                "Hey! I be your prey, not the others!",
                "A little sting so you don't forget me.",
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
                "Magischer Pfeil - deiner sieht davon nichts.",
                "Die Geister fliegen mit diesem Schuss.",
                "Funken und Federn - und du fällst.",
            },
            En = {
                "Arcane arrow - yours sees nothing of it.",
                "The spirits fly with this shot.",
                "Sparks and feathers - and you fall.",
            },
        },
    },
    ["Aspekt des Affen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Behänd wie ein Affe - try me!",
                "Der Affen-Aspekt: Du triffst mich nicht!",
                "Ich tanze um dich herum!",
            },
            En = {
                "Nimble as an ape - try me!",
                "Aspect of the monkey: you won't hit me!",
                "I dance around you!",
            },
        },
    },
    ["Aspekt des Falken@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Falkenauge - nichts entgeht mir.",
                "Der Aspekt des Falken schärft meinen Blick.",
                "Ich sehe deine Schwachstelle, {ziel}.",
            },
            En = {
                "Hawk eye - nothing escapes me.",
                "The aspect of the hawk sharpens my sight.",
                "I see your weak spot, {ziel}.",
            },
        },
    },
    ["Aspekt des Geparden@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Gepardentempo - ihr seht nur meinen Staub!",
                "Keiner rennt schneller über die Savanne!",
                "Der Wind trägt mich!",
            },
            En = {
                "Cheetah pace - you only see my dust!",
                "Nobody runs faster across the savanna!",
                "The wind carries me!",
            },
        },
    },
    ["Aspekt des Rudels@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Rudel-Aspekt - wir ziehen gemeinsam!",
                "Der Wolf in mir führt den Weg.",
                "Folgt meiner Fährte, Geschwister!",
            },
            En = {
                "Aspect of the pack - we move together!",
                "The wolf in me leads the way.",
                "Follow my trail, brothers and sisters!",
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
                "Der Horizont gehört jetzt mir.",
                "Warte - ich schaue mal kurz durch ihren Blick.",
            },
            En = {
                "I see through the eyes of the beast.",
                "The horizon is mine now.",
                "Wait - let me look through her gaze a moment.",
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
                "Zitter nur schön, {ziel}!",
                "Mein Schuss trifft und die Welt bebt.",
                "Wackelnde Knie gefällig?",
            },
            En = {
                "Tremble nicely, {ziel}!",
                "My shot hits and the world shakes.",
                "Shaky knees, anyone?",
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
                "Gezielt - und getroffen, {ziel}!",
                "Mein Pfeil kennt seinen Weg.",
                "Das war kein Zufall, das war Absicht!",
            },
            En = {
                "Aimed - and hit, {ziel}!",
                "My arrow knows its way.",
                "Dat was no accident, dat was intent!",
            },
        },
    },
    ["Humanoide aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Ich rieche Menschenfleisch in der Luft.",
                "Jemand läuft da herum - zwei Meilen, windwärts.",
                "Die Spur ist warm. Humanoide, glaub ich.",
            },
            En = {
                "I smell human flesh in the air.",
                "Someone is out there - two miles, downwind.",
                "The trail is warm. Humanoids, I believe.",
            },
        },
    },
    ["Mal des Jägers@Hunter"] = {
        cat = "Hunter",
        chance = 15,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "Du trägst jetzt mein Mal, {ziel} - meine Beute!",
                "Abonniert: eine Falle aus Federn und Pfeilen!",
                "Das Mal macht dich zu meiner Jagd.",
            },
            En = {
                "You bear my mark now, {ziel} - my prey!",
                "Subscribed: a trap of feathers and arrows!",
                "The mark makes you my hunt.",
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
                "Ein Schuss, viele Ziele - Spartagile!",
                "Regnet Pfeile, ihre Mädels!",
                "Mein Köcher wird jetzt kurz gehalten.",
            },
            En = {
                "One shot, many targets - thrift!",
                "Arrows rain, ladies!",
                "My quiver gets emptied right now.",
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
                "Mungo-Attacke - die Tierwelt hält zusammen!",
                "Klein, flink und bissig!",
                "Sag deiner Kleidung tschüss, {ziel}!",
            },
            En = {
                "Mongoose attack - the beasts stick together!",
                "Small, quick and bitey!",
                "Say goodbye to your clothes, {ziel}!",
            },
        },
    },
    ["Raptorstoß@Hunter"] = {
        cat = "Hunter",
        chance = 5,
        selfCast = false,
        mode = "enemy",
        messages = {
            De = {
                "RAPTOR! Feste Zuschlagen!",
                "Wie ein Raptor aus dem Dschungel!",
                "Klauen vor, {ziel} - Raptorstoß!",
            },
            En = {
                "RAPTOR! Strike hard!",
                "Like a raptor out of the jungle!",
                "Claws forward, {ziel} - raptor strike!",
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
                "Distanz schützt vor dem Donnerschlag, {ziel}!",
                "Zurück - aus deiner Reichweite!",
                "Weiche aus, tanze weg, bleib am Leben!",
            },
            En = {
                "Distance protects from the thunderclap, {ziel}!",
                "Back - out of your reach!",
                "Dodge, dance away, stay alive!",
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
                "Sssschlangenbiss - Gift fließt durch deine Adern!",
                "Wässer der Sümpfe flüstern dir Gift zu.",
                "Ein Stich und das Gift sitzt.",
            },
            En = {
                "Sssserpent sting - poison flows through your veins!",
                "The swamp waters whisper poison to you.",
                "One sting and the venom sits.",
            },
        },
    },
    ["Tier freigeben@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        messages = {
            De = {
                "Geh, kleiner Freund - jag für die Horde!",
                "Frei für dich - komm wieder, wenn du satt bist.",
                "Lauf, mein Freund - die Welt gehört dir.",
            },
            En = {
                "Go, little friend - hunt for the Horde!",
                "Free for you - come back when you're fed.",
                "Run, my friend - the world is yours.",
            },
        },
    },
    ["Tier füttern@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        messages = {
            De = {
                "Hier, iss - ein starker Begleiter muss satt sein.",
                "Guten Appetit, Kleiner!",
                "Friss, wachse - und nächste Woche ängstigen wir Feinde!",
            },
            En = {
                "Here, eat - a strong companion must be fed.",
                "Enjoy your meal, little one!",
                "Eat, grow - and next week we scare enemies!",
            },
        },
    },
    ["Tier heilen@Hunter"] = {
        cat = "Hunter",
        chance = 30,
        selfCast = true,
        messages = {
            De = {
                "Still halt - ich verbinde deine Wunden.",
                "Die Geister heilen dich, kleiner Freund.",
                "Warte, das muss schnell gehen.",
            },
            En = {
                "Hold still - I dress your wounds.",
                "The spirits heal you, little friend.",
                "Wait, this must be quick.",
            },
        },
    },
    ["Tier rufen@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        selfCast = true,
        messages = {
            De = {
                "Komm zu mir, Freund der Wildnis!",
                "Die Bestie erwacht - für die Horde!",
                "Mein Begleiter antwortet meinem Ruf!",
            },
            En = {
                "Come to me, friend of the wild!",
                "The beast awakens - for the Horde!",
                "My companion answers my call!",
            },
        },
    },
    ["Tier wiederbeleben@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        messages = {
            De = {
                "Die Geister geben dich zurück - wach auf, Freund!",
                "Noch ist nicht alles vorbei. Kehre zurück!",
                "Dein Leben ist zu kostbar für die Ahnen, um es zu behalten.",
            },
            En = {
                "The spirits give you back - wake up, friend!",
                "Not everything is over yet. Return!",
                "Your life is too precious for the ancestors to keep.",
            },
        },
    },
    ["Untote aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Ich spüre kalte Knochen in der Nähe.",
                "Verrottetes in Sichtweite.",
                "Der Geruch von Grab und Grabwasser - Untote!",
            },
            En = {
                "I sense cold bones nearby.",
                "Rotten matter in sight.",
                "The smell of grave and grave water - undead!",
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
                "LAUF! Du hast zwei Beine, benutz sie!",
                "Angst rieche ich - süßer als Honig.",
                "Zittere, Bestie - und flieh vor mir!",
            },
            En = {
                "RUN! You have two legs, use them!",
                "Fear I smell - sweeter than honey.",
                "Tremble, beast - and flee from me!",
            },
        },
    },
    ["Wildtiere aufspüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Frischer Tritt hier irgendwo.",
                "Die Wildnis flüstert - ich lausche.",
                "Hufspuren im Dreck. Sehr gut.",
            },
            En = {
                "Fresh tracks somewhere around here.",
                "The wilderness whispers - I listen.",
                "Hoofprints in the dirt. Very good.",
            },
        },
    },
    ["Wildtier zähmen@Hunter"] = {
        cat = "Hunter",
        chance = 90,
        messages = {
            De = {
                "Still, kleiner Freund - ich mein's gut mit dir.",
                "Dein Geist soll mein Geist sein.",
                "Wir werden ein gutes Team, du wirst sehen.",
            },
            En = {
                "Easy, little friend - I mean you well.",
                "Your spirit shall be my spirit.",
                "We will make a good team, you'll see.",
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
                "Flügelschlagen bringt dich nicht weiter, {ziel}!",
                "Kleines Trimmen am Geflügel!",
                "Der Flügelschlag - direkt von mir!",
            },
            En = {
                "Wing flapping won't help you, {ziel}!",
                "A little trimming on the plumage!",
                "The wing clip - straight from me!",
            },
        },
    },
    ["Untote spüren@Hunter"] = {
        cat = "Hunter",
        chance = 45,
        selfCast = true,
        messages = {
            De = {
                "Kalte Präsenz - die Toten marschieren.",
                "Ich fühle ein Grab, das noch nicht ruht.",
                "Verlassene in der Nähe - auf die Knochen, Genossen!",
            },
            En = {
                "Cold presence - the dead are marching.",
                "I feel a grave that does not rest yet.",
                "Forsaken nearby - on the bones, comrades!",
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
