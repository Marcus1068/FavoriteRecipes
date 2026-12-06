/// The words that name each cooking action, written in lowercase without accents.
/// Each entry is a regular expression for a whole word; "\w*" allows prefixes and endings.
/// Order within a list doesn't matter. Short or ambiguous words are spelled out in full
/// ("tagliare", not "tagli\w*", which would also match "tagliatelle").
nonisolated enum CookingActionWords {
    static let all: [CookingAction: [String]] = [
        .oven: [
            // German
            #"\w*ofen\w*"#, #"vorheiz\w*"#, #"vorgeheizt\w*"#, #"\w*backen"#, #"backt"#, #"gebacken\w*"#,
            #"uberback\w*"#, #"gratinier\w*"#,
            // English
            "oven", #"preheat\w*"#, #"bake[ds]?"#, "baking", #"roast(?:s|ed|ing)?"#,
            // Spanish
            "horno", #"hornea\w*"#, #"precalienta\w*"#,
            // Italian
            "forno", #"inforna\w*"#, #"preriscalda\w*"#, #"gratina\w*"#,
            // French ("four" alone is also the English number)
            #"(?:au|du|le) four"#, #"enfourn\w*"#, #"prechauff\w*"#, #"gratiner"#
        ],
        .chop: [
            #"\w*schneid\w*"#, #"\w*geschnitten\w*"#, #"\w*wurfel(?:n|t|e)?"#, #"hack(?:en|e|t)"#, #"gehackt\w*"#,
            #"zerkleiner\w*"#, #"hobel(?:n|t)"#, #"raspel(?:n|t)"#, #"\w*reiben"#, #"gerieben\w*"#,
            #"chop(?:s|ped|ping)?"#, #"dic(?:e|es|ed|ing)"#, #"slic(?:e|es|ed|ing)"#, #"minc(?:e|es|ed|ing)"#,
            #"grat(?:e|es|ed|ing)"#, "julienne", #"cut(?:s|ting)?"#,
            #"pic(?:a|ar|ad[oa]s?)"#, #"cort(?:a|ar|ad[oa]s?)"#, #"trocea\w*"#, #"ralla\w*"#,
            #"trita(?:re|te|to|ta|ti)?"#, #"tagli(?:a|are|ate|ato|ata|ati)"#, #"affetta\w*"#, #"grattugia\w*"#,
            #"emince\w*"#, #"emincer"#, #"hach(?:er|ez|e|es|ees)"#, #"coupe[rz]?"#, #"decoupe[rz]?"#, #"rape[rz]?"#,
            // Peeling goes with the knife work.
            #"schal(?:en|t)"#, #"geschalt\w*"#, #"peel(?:s|ed|ing)?"#, #"pela(?:r|d[oa]s?)?"#,
            #"sbucci\w*"#, #"pela(?:re|te)"#, #"epluch\w*"#, #"pele[rz]"#
        ],
        .boil: [
            #"\w*koch(?:en|t|e)"#, #"kochend\w*"#, #"\w*kochel\w*"#, #"blanchier\w*"#, #"sieden"#,
            #"boil\w*"#, #"simmer\w*"#, #"blanch(?:es|ed|ing)?"#, #"poach\w*"#,
            #"hierv\w*"#, #"herv\w*"#, #"cuec[ea]\w*"#, #"cocer"#, #"escalfa\w*"#,
            #"\w*boll\w*"#, #"lessa(?:re|te|to)?"#,
            #"bouill\w*"#, #"fremi\w*"#, #"ebullition"#, #"blanchi[rs]?"#, #"pocher"#
        ],
        .fry: [
            #"\w*braten"#, #"\w*brat(?:e|t)"#, #"gebraten\w*"#, #"frittier\w*"#, #"rost(?:en|e|et)"#,
            #"sautier\w*"#, #"\w*dunst(?:en|e|et)"#, #"schwitz(?:en|e|t)"#,
            #"fr(?:y|ies|ied|ying)"#, #"sear(?:s|ed|ing)?"#, #"saute(?:s|ed|ing)?"#, #"sauteed"#,
            #"fr(?:ie|ei)\w*"#, #"sofr(?:ie|ei)\w*"#, #"dor(?:a|ar|ad[oa]s?)"#, #"saltea\w*"#,
            #"\w*frigg\w*"#, #"soffritt\w*"#, #"rosola\w*"#, #"salta(?:re|te|to)"#,
            #"poel\w*"#, #"fri(?:re|t|ts|te|tes)"#, "revenir", #"dor(?:er|ez)"#, #"saisi(?:r|ssez)"#, #"rissol\w*"#
        ],
        .stir: [
            #"\w*ruhr(?:en|e|t)"#, #"\w*geruhrt"#, #"unterheb\w*"#, #"untergehoben"#, #"\w*misch(?:en|e|t)"#,
            #"vermeng\w*"#,
            #"stir(?:s|red|ring)?"#, #"mix(?:es|ed|ing)?"#, #"fold(?:s|ed|ing)? in"#, #"combin(?:e|es|ed|ing)"#,
            #"remov(?:er|ido)"#, #"remuev\w*"#, #"mezcl\w*"#, #"incorpor\w*"#,
            #"mescol\w*"#, #"amalgam\w*"#,
            #"remu(?:er|ez|ant)"#, #"melang(?:er|ez|e)"#
        ],
        .whisk: [
            #"verquirl\w*"#, #"\w*schlag(?:en|t)"#, #"\w*geschlagen"#, #"schaumig"#,
            #"whisk\w*"#, #"beat(?:s|en|ing)?"#,
            #"bat(?:e|ir|ido|ida|idos|idas)"#, #"montar"#,
            #"sbatt\w*"#, #"frust(?:a|are|ate)"#, #"monta(?:re|te)"#,
            #"fouett\w*"#, #"batt(?:re|ez|u|ue|us|ues)"#
        ],
        .knead: [#"\w*knet\w*"#, #"knead\w*"#, #"amas\w*"#, #"impast\w*"#, #"petri[rs]"#, #"petrissez"#],
        .blend: [
            #"purier\w*"#, #"mix(?:en|t)"#, #"stabmixer\w*"#,
            #"blend\w*"#, #"puree(?:s|d)?"#, #"puree"#,
            #"tritur\w*"#, #"licua\w*"#, #"frull\w*"#, #"mixa\w*"#, #"mixe[rz]?"#
        ],
        .grill: [#"grill\w*"#, "barbecue", "bbq", "parrilla", "plancha", #"brasa"#, #"\w*griglia\w*"#],
        .drain: [
            #"abgie(?:ss|ß)\w*"#, #"abgegossen"#, #"abtropf\w*"#, #"abseih\w*"#,
            #"drain\w*"#, #"strain\w*"#,
            #"escurr\w*"#, #"cuela\w*"#, #"colar"#,
            #"scola\w*"#, #"sgocciol\w*"#,
            #"egoutt\w*"#
        ],
        .season: [
            #"\w*wurz(?:en|e|t)"#, #"gewurzt"#, #"abschmeck\w*"#, #"salz(?:en|e|t)"#, #"pfeffer(?:n|t)"#,
            #"nach geschmack"#,
            #"season\w*"#, "to taste",
            #"sazona\w*"#, #"salpimienta\w*"#, "al gusto", "a gusto",
            #"insaporit\w*"#, #"aggiusta\w*"#, #"q\.?\s?b"#, "quanto basta",
            #"assaisonn\w*"#, #"sale(?:r|z)"#, #"poivre(?:r|z)"#, #"selon (?:votre )?gout"#
        ],
        .chill: [
            #"\w*kuhl\w*"#, "kalt stellen", "kaltstellen", #"\w*gefrier\w*"#, #"einfrier\w*"#,
            #"chill\w*"#, #"refrigerat\w*"#, "fridge", #"freez\w*"#,
            "nevera", #"refrigera\w*"#, #"congel\w*"#, #"enfria\w*"#,
            #"frigo\w*"#, #"raffredd\w*"#, #"refroidi\w*"#
        ],
        .rest: [
            #"ruh(?:en|t)"#, "gehen lassen", "quellen lassen", "ziehen lassen", "abkuhlen lassen",
            #"(?:let|leave) (?:it )?(?:to )?(?:rest|rise|stand)"#, #"rest for"#, "resting", #"prov(?:e|ing)"#,
            #"repos(?:ar|e|ad)\w*"#, #"leva(?:r|do)"#,
            #"ripos\w*"#, #"lievit\w*"#,
            #"repose[rz]?"#, "laisser lever", "laissez lever"
        ],
        .serve: [
            #"servier\w*"#, #"anricht\w*"#, #"garnier\w*"#,
            #"serv(?:e|ed|ing)"#, #"garnish\w*"#,
            #"servir"#, #"sirv\w*"#, #"emplat\w*"#, #"decor(?:a|ar|ad[oa]s?)"#,
            #"servi(?:re|te)"#, #"impiatt\w*"#, #"guarni\w*"#,
            #"servez"#, #"dress(?:er|ez)"#
        ]
    ]
}
