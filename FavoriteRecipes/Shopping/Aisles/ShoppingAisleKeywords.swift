// swiftlint:disable line_length
/// The words that put an ingredient into an aisle, in German, English, Spanish, Italian and French.
///
/// Give the singular; plurals with a short ending are found on their own. Write a keyword for
/// something that would otherwise land in the wrong aisle ("Tomatenmark", "Kokosmilch"), because
/// the longest keyword wins. Keywords of one to three letters only match whole words.
nonisolated enum ShoppingAisleKeywords {
    static let all: [(ShoppingAisle, [String])] = [
        (.produce, [
            // German
            "Apfel", "Äpfel", "Birne", "Banane", "Zitrone", "Limette", "Orange", "Mandarine", "Grapefruit", "Traube", "Erdbeere", "Himbeere", "Heidelbeere", "Blaubeere", "Johannisbeere", "Kirsche", "Pfirsich", "Aprikose", "Pflaume", "Mango", "Ananas", "Melone", "Kiwi", "Avocado", "Feige", "Granatapfel", "Rhabarber",
            "Tomate", "Gurke", "Paprika", "Zwiebel", "Lauchzwiebel", "Frühlingszwiebel", "Schalotte", "Knoblauch", "Lauch", "Porree", "Karotte", "Möhre", "Kartoffel", "Süßkartoffel", "Zucchini", "Aubergine", "Kürbis", "Brokkoli", "Blumenkohl", "Kohl", "Weißkohl", "Rotkohl", "Wirsing", "Rosenkohl", "Grünkohl", "Kohlrabi", "Spinat", "Mangold", "Salat", "Rucola", "Feldsalat", "Eisbergsalat", "Sellerie", "Staudensellerie", "Fenchel", "Spargel", "Pilz", "Champignon", "Pfifferling", "Steinpilz", "Mais", "Maiskolben", "Erbse", "Zuckerschote", "Bohne", "Radieschen", "Rettich", "Rote Bete", "Pastinake", "Ingwer", "Chili", "Peperoni", "Okra", "Artischocke",
            "Petersilie", "Schnittlauch", "Basilikum", "Koriandergrün", "Dill", "Minze", "Rosmarin", "Thymian", "Salbei", "Estragon", "Kräuter", "Frische Kräuter",
            // English
            "apple", "pear", "banana", "lemon", "lime", "orange", "grape", "strawberry", "strawberries", "raspberry", "raspberries", "blueberry", "blueberries", "cherry", "cherries", "peach", "peaches", "apricot", "plum", "mango", "pineapple", "melon", "avocado", "fig",
            "tomato", "tomatoes", "cucumber", "bell pepper", "onion", "spring onion", "scallion", "shallot", "garlic", "leek", "carrot", "potato", "potatoes", "sweet potato", "zucchini", "courgette", "eggplant", "aubergine", "pumpkin", "squash", "broccoli", "cauliflower", "cabbage", "kale", "spinach", "lettuce", "arugula", "rocket", "celery", "fennel", "asparagus", "mushroom", "corn", "pea", "green beans", "radish", "beetroot", "parsnip", "ginger", "chilli", "jalapeno",
            "parsley", "chives", "basil", "cilantro", "fresh coriander", "dill", "mint", "rosemary", "thyme", "sage", "herbs", "fresh herbs",
            // Spanish
            "manzana", "pera", "plátano", "limón", "lima", "naranja", "uva", "fresa", "frambuesa", "cereza", "melocotón", "piña", "aguacate",
            "tomate", "pepino", "pimiento", "cebolla", "cebolleta", "chalota", "ajo", "puerro", "zanahoria", "patata", "papa", "calabacín", "berenjena", "calabaza", "brócoli", "coliflor", "col", "espinaca", "lechuga", "apio", "espárrago", "champiñón", "seta", "maíz", "guisante", "judía verde", "jengibre", "perejil", "cilantro", "albahaca", "menta", "romero", "tomillo",
            // Italian
            "mela", "pera", "banana", "limone", "arancia", "uva", "fragola", "lampone", "ciliegia", "pesca", "albicocca", "ananas",
            "pomodoro", "pomodori", "pomodorini", "cetriolo", "peperone", "peperoni", "cipolla", "cipollotto", "scalogno", "aglio", "porro", "carota", "patata", "zucchina", "zucchine", "melanzana", "zucca", "broccolo", "broccoli", "cavolfiore", "cavolo", "spinaci", "lattuga", "insalata", "rucola", "sedano", "finocchio", "asparago", "asparagi", "fungo", "funghi", "champignon", "mais", "pisello", "piselli", "fagiolini", "zenzero", "peperoncino", "prezzemolo", "basilico", "menta", "rosmarino", "timo", "salvia", "erba cipollina",
            // French
            "pomme", "poire", "banane", "citron", "citron vert", "orange", "raisin", "fraise", "framboise", "cerise", "pêche", "abricot", "ananas", "avocat",
            "tomate", "concombre", "poivron", "oignon", "échalote", "ail", "poireau", "carotte", "pomme de terre", "pommes de terre", "courgette", "aubergine", "potiron", "brocoli", "chou-fleur", "chou", "épinard", "laitue", "salade", "roquette", "céleri", "fenouil", "asperge", "champignon", "maïs", "petit pois", "haricots verts", "radis", "gingembre", "piment", "persil", "ciboulette", "basilic", "coriandre fraîche", "menthe", "romarin", "thym", "sauge", "fines herbes"
        ]),
        (.bakery, [
            "Brot", "Brötchen", "Baguette", "Toast", "Toastbrot", "Ciabatta", "Fladenbrot", "Brezel", "Croissant", "Tortilla", "Wrap", "Pita", "Burgerbrötchen", "Laugenbrötchen",
            "bread", "bun", "buns", "rolls", "bread rolls", "baguette", "toast", "ciabatta", "flatbread", "croissant", "tortilla", "tortillas", "wrap", "pita", "naan", "bagel",
            "pan", "panecillo", "barra de pan", "pane", "panino", "panini", "focaccia", "piadina", "pain", "pain de mie", "brioche"
        ]),
        (.dairy, [
            "Milch", "Vollmilch", "Buttermilch", "Butter", "Sahne", "Schlagsahne", "Saure Sahne", "Schmand", "Crème fraîche", "Joghurt", "Quark", "Frischkäse", "Käse", "Parmesan", "Mozzarella", "Burrata", "Feta", "Gouda", "Emmentaler", "Bergkäse", "Ricotta", "Mascarpone", "Hüttenkäse", "Ei", "Eier", "Eigelb", "Eiweiß", "Margarine", "Kefir", "Skyr",
            "milk", "buttermilk", "butter", "cream", "heavy cream", "sour cream", "creme fraiche", "yogurt", "yoghurt", "cream cheese", "cheese", "cheddar", "parmesan", "mozzarella", "feta", "ricotta", "mascarpone", "cottage cheese", "egg", "eggs", "egg yolk", "egg white", "margarine",
            "leche", "mantequilla", "nata", "crema", "yogur", "queso", "huevo", "huevos",
            "latte", "burro", "panna", "yogurt", "formaggio", "parmigiano", "pecorino", "grana", "gorgonzola", "uovo", "uova", "tuorlo", "tuorli",
            "lait", "beurre", "crème", "crème fraîche", "yaourt", "fromage", "fromage blanc", "gruyère", "comté", "chèvre", "œuf", "oeuf", "oeufs", "jaune d'oeuf"
        ]),
        (.meatAndFish, [
            "Fleisch", "Hackfleisch", "Hack", "Rinderhack", "Rind", "Rindfleisch", "Schwein", "Schweinefleisch", "Schnitzel", "Steak", "Filet", "Braten", "Gulasch", "Hähnchen", "Hühnchen", "Huhn", "Hähnchenbrust", "Brust", "Schenkel", "Keule", "Pute", "Truthahn", "Ente", "Lamm", "Kalb", "Speck", "Bacon", "Schinken", "Wurst", "Bratwurst", "Würstchen", "Salami", "Chorizo", "Pancetta", "Guanciale", "Prosciutto", "Leberkäse",
            "Fisch", "Lachs", "Thunfisch", "Kabeljau", "Seelachs", "Forelle", "Dorade", "Zander", "Garnele", "Shrimp", "Krabbe", "Muschel", "Miesmuschel", "Tintenfisch", "Calamari", "Sardelle",
            "meat", "minced meat", "ground beef", "mince", "beef", "pork", "steak", "fillet", "filet", "chicken", "chicken breast", "chicken thigh", "turkey", "duck", "lamb", "veal", "bacon", "ham", "sausage", "sausages", "salami", "fish", "salmon", "tuna", "cod", "trout", "shrimp", "prawn", "prawns", "mussel", "squid", "anchovy", "anchovies",
            "carne", "carne picada", "ternera", "cerdo", "pollo", "pechuga", "pavo", "cordero", "jamón", "beicon", "salchicha", "chorizo", "pescado", "salmón", "atún", "bacalao", "gamba", "gambas", "langostino", "mejillón", "calamar", "anchoa",
            "carne macinata", "manzo", "maiale", "vitello", "pollo", "petto di pollo", "tacchino", "anatra", "agnello", "prosciutto", "speck", "pancetta", "guanciale", "salsiccia", "pesce", "salmone", "tonno", "merluzzo", "gambero", "gamberi", "gamberetti", "cozze", "vongole", "calamaro", "calamari", "acciuga", "acciughe",
            "viande", "viande hachée", "boeuf", "bœuf", "porc", "veau", "poulet", "blanc de poulet", "dinde", "canard", "agneau", "jambon", "lardons", "saucisse", "poisson", "saumon", "thon", "cabillaud", "crevette", "crevettes", "moule", "moules", "calmar", "anchois"
        ]),
        (.pantry, [
            "Nudeln", "Pasta", "Spaghetti", "Penne", "Fusilli", "Tagliatelle", "Lasagneplatten", "Reis", "Risottoreis", "Basmatireis", "Couscous", "Bulgur", "Quinoa", "Linsen", "Kichererbsen", "Haferflocken", "Müsli", "Cornflakes", "Semmelbrösel", "Paniermehl",
            "Öl", "Olivenöl", "Rapsöl", "Sonnenblumenöl", "Sesamöl", "Pflanzenöl", "Speiseöl", "Essig", "Balsamico", "Apfelessig", "Weißweinessig", "Senf", "Ketchup", "Mayonnaise", "Sojasoße", "Sojasauce", "Brühe", "Gemüsebrühe", "Hühnerbrühe", "Fond", "Tomatenmark", "Passierte Tomaten", "Dosentomaten", "Gehackte Tomaten", "Kokosmilch", "Erdnussbutter", "Honig", "Marmelade", "Nutella", "Ahornsirup", "Oliven", "Kapern", "Gewürzgurken", "Pesto", "Nüsse", "Mandeln", "Walnüsse", "Haselnüsse", "Pinienkerne", "Cashewkerne", "Rosinen", "Kidneybohnen", "Weiße Bohnen", "Dosenmais",
            "pasta", "spaghetti", "noodles", "rice", "couscous", "quinoa", "lentils", "chickpeas", "oats", "rolled oats", "breadcrumbs", "panko",
            "oil", "olive oil", "vegetable oil", "sesame oil", "vinegar", "balsamic", "mustard", "ketchup", "mayonnaise", "soy sauce", "stock", "broth", "tomato paste", "canned tomatoes", "chopped tomatoes", "passata", "coconut milk", "peanut butter", "honey", "jam", "maple syrup", "olives", "capers", "pesto", "nuts", "almonds", "walnuts", "pine nuts", "raisins", "kidney beans",
            "salsa", "pasta", "fideos", "arroz", "lentejas", "garbanzos", "pan rallado", "aceite", "aceite de oliva", "vinagre", "mostaza", "caldo", "tomate triturado", "concentrado de tomate", "miel", "aceitunas", "almendras", "nueces",
            "pasta", "spaghetti", "penne", "rigatoni", "linguine", "lasagne", "riso", "lenticchie", "ceci", "pangrattato", "olio", "olio d'oliva", "olio extravergine", "aceto", "aceto balsamico", "senape", "brodo", "concentrato di pomodoro", "passata di pomodoro", "pelati", "miele", "olive", "capperi", "pinoli", "mandorle", "noci",
            "pâtes", "nouilles", "riz", "lentilles", "pois chiches", "chapelure", "huile", "huile d'olive", "vinaigre", "moutarde", "bouillon", "fond de veau", "concentré de tomate", "tomates concassées", "lait de coco", "miel", "confiture", "olives", "câpres", "amandes", "noix", "pignons"
        ]),
        (.baking, [
            "Mehl", "Weizenmehl", "Dinkelmehl", "Vollkornmehl", "Speisestärke", "Stärke", "Zucker", "Puderzucker", "Rohrzucker", "Brauner Zucker", "Vanillezucker", "Hefe", "Trockenhefe", "Backpulver", "Natron", "Kakao", "Kakaopulver", "Schokolade", "Zartbitterschokolade", "Kuvertüre", "Schokostreusel", "Gelatine", "Vanille", "Vanilleschote", "Vanilleextrakt", "Mandelmehl", "Kokosraspeln", "Marzipan",
            "flour", "cornstarch", "cornflour", "sugar", "powdered sugar", "icing sugar", "brown sugar", "yeast", "dry yeast", "baking powder", "baking soda", "cocoa", "cocoa powder", "chocolate", "dark chocolate", "chocolate chips", "gelatin", "vanilla", "vanilla extract", "vanilla pod",
            "harina", "maicena", "azúcar", "levadura", "chocolate", "cacao", "vainilla",
            "farina", "fecola", "amido di mais", "zucchero", "lievito", "lievito di birra", "cioccolato", "cacao", "vaniglia", "colla di pesce",
            "farine", "fécule", "maïzena", "sucre", "sucre glace", "levure", "levure chimique", "chocolat", "cacao", "vanille", "gélatine"
        ]),
        (.spices, [
            "Salz", "Meersalz", "Pfeffer", "Schwarzer Pfeffer", "Paprikapulver", "Edelsüß", "Rosenscharf", "Curry", "Currypulver", "Kurkuma", "Kreuzkümmel", "Kümmel", "Zimt", "Muskat", "Muskatnuss", "Nelken", "Lorbeer", "Lorbeerblatt", "Oregano", "Majoran", "Chiliflocken", "Cayennepfeffer", "Koriander", "Kardamom", "Anis", "Sternanis", "Piment", "Gewürz", "Gewürze", "Italienische Kräuter", "Kräuter der Provence", "Garam Masala", "Ras el Hanout",
            "salt", "sea salt", "pepper", "black pepper", "paprika", "smoked paprika", "curry powder", "turmeric", "cumin", "cinnamon", "nutmeg", "cloves", "bay leaf", "bay leaves", "oregano", "marjoram", "chili flakes", "cayenne", "coriander", "cardamom", "spice", "spices", "italian seasoning",
            "sal", "pimienta", "pimentón", "comino", "canela", "nuez moscada", "orégano", "laurel", "especias",
            "sale", "sale grosso", "pepe", "pepe nero", "paprica", "curcuma", "cumino", "cannella", "noce moscata", "chiodi di garofano", "alloro", "origano", "spezie",
            "sel", "fleur de sel", "poivre", "paprika", "curcuma", "cumin", "cannelle", "muscade", "noix de muscade", "clou de girofle", "laurier", "origan", "herbes de provence", "épices"
        ]),
        (.frozen, [
            "Rahmspinat", "Pommes", "Pommes frites", "Curly Fries", "Kroketten", "Eis", "Speiseeis", "Vanilleeis", "Eiswürfel", "Blätterteig", "Fischstäbchen",
            "fries", "french fries", "curly fries", "ice cream", "ice cubes", "puff pastry",
            "patatas fritas", "helado", "hielo", "hojaldre",
            "patatine fritte", "gelato", "ghiaccio", "pasta sfoglia",
            "frites", "glace", "glaçons", "pâte feuilletée"
        ]),
        (.drinks, [
            "Wasser", "Mineralwasser", "Sprudel", "Saft", "Orangensaft", "Apfelsaft", "Zitronensaft", "Limettensaft", "Wein", "Weißwein", "Rotwein", "Sekt", "Prosecco", "Bier", "Cola", "Limonade", "Kaffee", "Espresso", "Tee", "Rum", "Wodka", "Gin", "Likör", "Amaretto",
            "water", "sparkling water", "juice", "orange juice", "lemon juice", "lime juice", "wine", "white wine", "red wine", "beer", "soda", "coffee", "espresso", "tea", "rum", "vodka", "gin", "liqueur",
            "agua", "zumo", "jugo", "vino", "vino blanco", "vino tinto", "cerveza", "café",
            "acqua", "succo", "succo di limone", "vino", "vino bianco", "vino rosso", "birra", "caffè",
            "eau", "jus", "jus de citron", "vin", "vin blanc", "vin rouge", "bière", "café"
        ])
    ]

    /// Words that send anything to the freezer, whatever it is ("TK-Erbsen", "frozen spinach").
    static let frozenMarkers = ["TK", "Tiefkühl", "tiefgekühlt", "frozen", "congelado", "congelada", "congelados", "surgelato", "surgelati", "surgelé", "surgelée", "surgelés"]
}
// swiftlint:enable line_length
