// crimbo26_farm.ash  -  Crimbo 2026 (Endless Hell Labyrinth) daily farmer
// Version 13, 17 Dec 2026: also reads the shared labyrinth copy that comes with the script
//   (data/crimbo26_accessible_shared.txt, refreshed by git update) and uses whichever copy, yours or
//   the shared one, lists more fight areas, so nobody has to paste their own
// Version 12, 17 Dec 2026: Hell's Bell Choir demons no longer count as fights in the wrong room (three in
//   a row used to stop the script); the survey reminds you to set the Choir's bells for attentive demons
// Version 11, 17 Dec 2026: buys nothing (no A Demonic Store items, no chicken vapor, no mall gems:
//   do those by hand); bold fights go to the rooms with the best estimated gem chance (bold monsters
//   dropped gems in 49% of fights at 225 steps out against 27% near 0,0), so far rooms with two of
//   your letters can beat near rooms with all three; location drops get up to 30 fights each (they
//   come in about 1 fight in 15); the survey and the end of a run remind you what to do by hand
// Version 10, 16 Dec 2026: phase 1 takes all five tubs first (5 adventures) so every resistance is up before the piles
// Version 9, 16 Dec 2026: packaged for KoLmafia's git checkout; c26f_terminal = none skips the terminal
// Version 8, 16 Dec 2026: bold letters come from the logged-in character's name, so anyone can run it
// Version 7, 16 Dec 2026: tops MP back up to 100 whenever it drops under 40 (before fights and buff casts)
// Version 6, 16 Dec 2026: checks each fight's room by the monster's letter (KoLmafia doesn't track the labyrinth room)
// Version 5, 16 Dec 2026: every labyrinth request is a GET (KoLmafia's visit_url POSTs by default,
//   and the labyrinth ignores POSTed actions: that is why places 'didn't open')
// Version 4, 16 Dec 2026: keeps going past places that won't open (only stops if nothing opens at all); tries more tubs
// Version 3, 16 Dec 2026: accessible-mode links (&page=1) and the game's live list of used-up places
// Version 2, 16 Dec 2026: gems paced toward an end-of-event goal (default 11,111 of each)
//
// Setup, once:
//   1. Install it: in the gCLI type  git checkout deomcg85/crimbo26-farm
//      (or put this file in KoLmafia's scripts folder by hand).
//   2. Nothing else is needed: a git install also puts crimbo26_accessible_shared.txt (a copy of
//      the labyrinth's accessible mode) in KoLmafia's data folder, and git update refreshes it.
//      For fresher data, save your own copy as crimbo26_accessible.txt in the data folder (switch
//      to accessible mode, select all, copy, paste into a text file). The script uses whichever
//      copy lists more fight areas: the labyrinth only grows.
//
// Run:
//   call crimbo26_farm.ash survey   reads everything, prints the plan, spends nothing
//   call crimbo26_farm.ash go       does the plan; asks before each phase
//
// It never buys anything: A Demonic Store items, chicken vapor and any gems from the mall are yours
// to buy by hand.
//
// Phases, in this order:
//   0. Free: finish any open fight or choice, read new grimoires (asks first), open lockboxes.
//   1. Gems: bring every Hell gem up to today's share of your goal (default 11,111 of each by
//      5 Jan 2027, so about 530 a day from zero). Your one Giant Vein of the day goes to Hell
//      diamonds while they're behind (no piles give diamonds). Then one bath in each of the five
//      tubs (two resistances each for 100 turns), and for each elemental gem: resistance buffs,
//      the maximizer and the furthest gem piles you can handle. Then gem veins for whatever is
//      still short.
//   2. Uniques: today's Helletype entry (RANDOM, for Material Puzzler), Lilith's pudding at
//      an oven, one of each of the 26 location drops you don't own, and the five tub buffs.
//   3. Bold fights: your remaining turns in rooms with your bold letters (the first three
//      letters of your character name: Deo -> D, E, O), plain area, best estimated gem chance
//      first: more of your letters and further from 0,0 both raise it.
//
// Settings (type in the gCLI, e.g.  set c26f_gemGoal = 12000):
//   c26f_gemGoal     11111    gems of each kind wanted by the end (1+10+100+1,000+10,000:
//                             one of every store item if each row costs ten times the last, a guess)
//   c26f_endDate     20270105 last day you'll farm (YYYYMMDD); today's share = what's left / days left
//   c26f_gemTarget   (unset)  a fixed number of each gem instead of the daily pace
//   c26f_gemTurns    0        most adventures phase 1 may spend (0 = no limit: gems come first)
//   c26f_pockets     false    also use piles and veins in the far pockets (their piles need 51 resistance)
//   c26f_dropFights  30    most fights per missing location drop (drops come in about 6.5% of fights)
//   c26f_mpLow       40    when MP is under this before a fight or a buff cast ...
//   c26f_mpRestore   100   ... restore it to at least this (uses your KoLmafia MP recovery settings)
//   c26f_keepTurns   0     adventures to leave unspent at the end
//   c26f_tubsFirst   true  phase 1 takes one bath of each tub type before the gem piles
//   c26f_tubBuffs    true  phase 2 takes one bath of each tub type (skipped if still active)
//   c26f_vapor       false phase 0 also uses one chicken vapor a day (+5 adventures) if you hold a
//                          spare one; it never buys one
//   c26f_terminal    RANDOM  what phase 2 types at the Helletype Terminal ("none" to skip)
//   c26f_deoArea     plain   "plain" keeps bold fights out of elemental damage; "any" allows all
//   c26f_boldRank    gems    "gems" ranks bold rooms by estimated gem chance (more of your letters
//                            and further out score higher); "near" uses the nearest rooms with all
//                            your letters, as before
//   c26f_boldFar     250     steps from 0,0 beyond which no extra gem chance is assumed (the fight
//                            log only reaches 226 steps); further rooms still win ties
//   c26f_boldLetters (unset) your bold letters, if the throbbing letters you see in fights aren't
//                            the first three letters of your name (e.g.  set c26f_boldLetters = DEO)
//
// How it moves (the same links accessible mode uses): crimbo26.php?action=poi&pos=X,Y&page=1
// opens a point of interest (a choice), crimbo26.php?action=adventure&pos=X,Y starts a fight in
// a room, crimbo26.php?action=leave closes a point of interest. Before it starts, it asks the game
// which places are used up (crimbo26.php?action=updates: the list accessible mode hides) and skips
// them. If a page still looks wrong it stops and saves it as crimbo26_lastpage.html.

script "crimbo26_farm.ash";

record place {
	string kind;   // fight, or the accessible-mode heading (Gem Vein, Pile of Hot Gems ...)
	string name;   // room name without "The"
	int x;
	int y;
	string code;   // three letters
	string elem;   // default hot cold stench spooky sleaze, or "" when unsure
	int man;       // steps from 0,0
};

place[int] FIGHT;
place[int] POI;
string[string] W1;
string[string] W2;
string[string] GEM;      // elem -> gem item name
string[string] GEMELEM;  // gem item name -> elem
string[int] ELEMS;
string[string] TUBFX;    // tub kind -> effect name
string[string] TUBGIVES; // tub kind -> "a,b" elements
location LAB;
int STOPS = 0;
int OPENED = 0;   // points of interest that opened this run
boolean HALT = false;
string HALTWHY = "";
int[string] START_GEMS;
string[int] LOG;
boolean[string] SPENT;   // "x,y" of places the game says are used up right now

// ---------- small helpers ----------

void head(string t) { print_html("<br><b><font color=#c0392b>" + t + "</font></b>"); }
void say(string t) { print_html("&nbsp;&nbsp;" + t); }
void good(string t) { print_html("&nbsp;&nbsp;<font color=#2e8b57>" + t + "</font>"); }
void warn(string t) { print_html("&nbsp;&nbsp;<font color=#d35400>" + t + "</font>"); }
void note(string t) { LOG[count(LOG)] = t; }

int iabs(int a) { return a < 0 ? -a : a; }
int pint(string p, int dflt) { string v = get_property(p); return v == "" ? dflt : to_int(v); }
boolean pbool(string p, boolean dflt) { string v = get_property(p); return v == "" ? dflt : (v == "true"); }
string pstr(string p, string dflt) { string v = get_property(p); return v == "" ? dflt : v; }

string norm(string w) { return replace_all(create_matcher("[^a-z]", to_lower_case(w)), ""); }

int owned(item it) {
	if (it == $item[none]) return 0;
	return item_amount(it) + closet_amount(it) + storage_amount(it) + display_amount(it) + equipped_amount(it);
}

int gems(string g) {
	item it = to_item(g);
	if (it == $item[none]) return 0;
	return item_amount(it) + closet_amount(it);
}

void halt(string why) {
	if (HALT) return;
	HALT = true;
	HALTWHY = why;
	warn("Stopping: " + why);
}

void save_page(string page) {
	buffer b;
	b.append(page);
	buffer_to_file(b, "crimbo26_lastpage.html");
}

string pos(place p) { return p.x + "," + p.y; }
string where(place p) { return "The " + p.name + " (" + p.x + ", " + p.y + ")"; }

boolean used_today(place p) {
	if (SPENT contains pos(p)) return true;
	return contains_text(";" + get_property("_c26f_used") + ";", ";" + pos(p) + ";");
}
void mark_used(place p) {
	set_property("_c26f_used", get_property("_c26f_used") + pos(p) + ";");
}

boolean in_pocket(place p) { return p.y >= 500; }

// ---------- area words (from the 41,458 rooms of 16 Dec; letters only, lower case) ----------

void words_init() {
	W1["abandoned"] = "spooky";
	W1["acrid"] = "stench";
	W1["adulterous"] = "sleaze";
	W1["arctic"] = "cold";
	W1["ashen"] = "hot";
	W1["awful"] = "default";
	W1["bestial"] = "default";
	W1["bilious"] = "stench";
	W1["blazing"] = "hot";
	W1["bloodstained"] = "spooky";
	W1["boreal"] = "cold";
	W1["burlesque"] = "sleaze";
	W1["calamitous"] = "default";
	W1["charred"] = "hot";
	W1["chilling"] = "cold";
	W1["clandestine"] = "sleaze";
	W1["contaminated"] = "stench";
	W1["creepy"] = "spooky";
	W1["deepfrozen"] = "cold";
	W1["detestable"] = "default";
	W1["deviant"] = "sleaze";
	W1["diabolical"] = "hot";
	W1["dirty"] = "stench";
	W1["dreadful"] = "spooky";
	W1["effluvious"] = "stench";
	W1["eldritch"] = "spooky";
	W1["embarrassing"] = "sleaze";
	W1["endothermic"] = "cold";
	W1["evil"] = "default";
	W1["exothermic"] = "hot";
	W1["feculent"] = "stench";
	W1["fetishistic"] = "sleaze";
	W1["fiendish"] = "default";
	W1["fiery"] = "hot";
	W1["frightening"] = "spooky";
	W1["frigid"] = "cold";
	W1["gasfired"] = "hot";
	W1["ghoulish"] = "spooky";
	W1["glacial"] = "cold";
	W1["greasy"] = "sleaze";
	W1["grody"] = "default,stench";
	W1["haunted"] = "spooky";
	W1["hedonistic"] = "sleaze";
	W1["horrible"] = "default";
	W1["hot"] = "hot";
	W1["hurlinducing"] = "stench";
	W1["hypothermic"] = "cold";
	W1["icy"] = "cold";
	W1["ignited"] = "hot";
	W1["illomened"] = "spooky";
	W1["impure"] = "stench";
	W1["indecent"] = "sleaze";
	W1["insufferable"] = "default";
	W1["jinxed"] = "spooky";
	W1["jkulhlaupian"] = "cold";
	W1["juicy"] = "sleaze";
	W1["junglehot"] = "hot";
	W1["junglescented"] = "stench";
	W1["junkcluttered"] = "default";
	W1["karmic"] = "default";
	W1["keening"] = "spooky";
	W1["kimchiscented"] = "stench";
	W1["kindled"] = "hot";
	W1["kinky"] = "sleaze";
	W1["klondikesque"] = "cold";
	W1["lavasoaked"] = "hot";
	W1["leprous"] = "stench";
	W1["lightless"] = "spooky";
	W1["loathsome"] = "default";
	W1["lowtemperature"] = "cold";
	W1["lurid"] = "sleaze";
	W1["macabre"] = "spooky";
	W1["malignant"] = "default";
	W1["miasmatic"] = "stench";
	W1["midwinter"] = "cold";
	W1["moist"] = "sleaze";
	W1["molten"] = "hot";
	W1["nasty"] = "default";
	W1["naughty"] = "sleaze";
	W1["nightmarish"] = "spooky";
	W1["nippy"] = "cold";
	W1["noisome"] = "stench";
	W1["nuclear"] = "hot";
	W1["obscene"] = "default";
	W1["odoriferous"] = "stench";
	W1["oleaginous"] = "sleaze";
	W1["ominous"] = "spooky";
	W1["overcooled"] = "cold";
	W1["overheated"] = "hot";
	W1["paranormal"] = "spooky";
	W1["pernicious"] = "default";
	W1["polar"] = "cold";
	W1["profane"] = "sleaze";
	W1["putrescent"] = "stench";
	W1["pyroclastic"] = "hot";
	W1["qiblitemperature"] = "hot";
	W1["quaking"] = "spooky";
	W1["quasipornographic"] = "sleaze";
	W1["queasinessinducing"] = "stench";
	W1["quiet"] = "default";
	W1["quitecold"] = "cold";
	W1["rancid"] = "stench";
	W1["raunchy"] = "sleaze";
	W1["redhot"] = "hot";
	W1["refrigerated"] = "cold";
	W1["ruined"] = "default,spooky";
	W1["scalding"] = "hot";
	W1["scary"] = "default";
	W1["sinister"] = "spooky";
	W1["snowy"] = "cold";
	W1["sordid"] = "sleaze";
	W1["stinking"] = "stench";
	W1["tandoori"] = "hot";
	W1["tawdry"] = "sleaze";
	W1["terrible"] = "default";
	W1["terrifying"] = "spooky";
	W1["toxic"] = "stench";
	W1["tundral"] = "cold";
	W1["uncanny"] = "spooky";
	W1["unclean"] = "stench";
	W1["unheated"] = "cold";
	W1["uninviting"] = "default";
	W1["unquenchable"] = "hot";
	W1["unwholesome"] = "sleaze";
	W1["venal"] = "sleaze";
	W1["verycold"] = "cold";
	W1["vexatious"] = "default";
	W1["vile"] = "stench";
	W1["volcanic"] = "hot";
	W1["voodoo"] = "spooky";
	W1["wanton"] = "sleaze";
	W1["whitehot"] = "hot";
	W1["winter"] = "cold";
	W1["witchy"] = "spooky";
	W1["wormridden"] = "stench";
	W1["wretched"] = "default";
	W1["xenoncooled"] = "cold";
	W1["xerothermic"] = "hot";
	W1["xrated"] = "sleaze";
	W1["xrayedbones"] = "spooky";
	W1["xshaped"] = "default";
	W1["xylenestinking"] = "stench";
	W1["yakhchltemperature"] = "cold";
	W1["yawning"] = "default,spooky";
	W1["yeasty"] = "stench";
	W1["yellowhot"] = "hot";
	W1["yielding"] = "sleaze";
	W1["zerodegree"] = "cold";
	W1["zerofun"] = "default";
	W1["zipperless"] = "sleaze";
	W1["zombie"] = "spooky";
	W1["zooscented"] = "stench";
	W1["zoroastrian"] = "hot";
	W2["angst"] = "default";
	W2["aphrodisiac"] = "sleaze";
	W2["apparition"] = "spooky";
	W2["armpit"] = "stench";
	W2["arson"] = "hot";
	W2["avalanche"] = "cold";
	W2["belch"] = "stench";
	W2["blaze"] = "hot";
	W2["blood"] = "default";
	W2["bone"] = "spooky";
	W2["bonechilling"] = "cold";
	W2["butter"] = "sleaze";
	W2["conflagration"] = "hot";
	W2["corpse"] = "spooky";
	W2["courtesans"] = "sleaze";
	W2["crud"] = "stench";
	W2["cryogenics"] = "cold";
	W2["culling"] = "default";
	W2["death"] = "spooky";
	W2["debauchery"] = "sleaze";
	W2["demon"] = "default";
	W2["dryice"] = "cold";
	W2["dung"] = "stench";
	W2["dutchoven"] = "hot";
	W2["effluent"] = "stench";
	W2["eruption"] = "hot";
	W2["evaporativecooling"] = "cold";
	W2["evil"] = "default,spooky";
	W2["exploitation"] = "sleaze";
	W2["fishnet"] = "sleaze";
	W2["flame"] = "hot";
	W2["flatus"] = "stench";
	W2["flensing"] = "default";
	W2["frost"] = "cold";
	W2["funeral"] = "spooky";
	W2["gasoline"] = "hot";
	W2["ghoul"] = "default";
	W2["glacier"] = "cold";
	W2["grave"] = "spooky";
	W2["grease"] = "sleaze";
	W2["gunk"] = "stench";
	W2["hags"] = "spooky";
	W2["halitosis"] = "stench";
	W2["heatstroke"] = "hot";
	W2["hoarfrost"] = "cold";
	W2["hookup"] = "sleaze";
	W2["horror"] = "default";
	W2["ice"] = "cold";
	W2["ichor"] = "stench";
	W2["idolatry"] = "spooky";
	W2["ignition"] = "hot";
	W2["injustice"] = "default";
	W2["innuendo"] = "sleaze";
	W2["jackolantern"] = "spooky";
	W2["jenkem"] = "stench";
	W2["jetfuel"] = "hot";
	W2["jiggle"] = "sleaze";
	W2["jkulhlaup"] = "cold";
	W2["judgment"] = "default";
	W2["kelvin"] = "cold";
	W2["kerosene"] = "hot";
	W2["kissing"] = "sleaze";
	W2["kitchenwaste"] = "stench";
	W2["kitsch"] = "default";
	W2["knucklebone"] = "spooky";
	W2["latrine"] = "stench";
	W2["lava"] = "hot";
	W2["legfreezing"] = "cold";
	W2["lichs"] = "spooky";
	W2["ligament"] = "default";
	W2["lubrication"] = "sleaze";
	W2["magma"] = "hot";
	W2["makeout"] = "sleaze";
	W2["manure"] = "stench";
	W2["mistral"] = "cold";
	W2["mortuary"] = "spooky";
	W2["murder"] = "default";
	W2["napalm"] = "hot";
	W2["nausea"] = "stench";
	W2["necromancers"] = "spooky";
	W2["nonpleasant"] = "default";
	W2["nudity"] = "sleaze";
	W2["numbing"] = "cold";
	W2["oblivion"] = "default";
	W2["occult"] = "spooky";
	W2["odor"] = "stench";
	W2["oleomargarine"] = "sleaze";
	W2["oven"] = "hot";
	W2["overcooling"] = "cold";
	W2["permafrost"] = "cold";
	W2["poltergeist"] = "spooky";
	W2["pomade"] = "sleaze";
	W2["prison"] = "default";
	W2["putrefaction"] = "stench";
	W2["pyre"] = "hot";
	W2["queasiness"] = "stench";
	W2["quickfreeze"] = "cold";
	W2["quicklime"] = "hot";
	W2["quieteerily"] = "spooky";
	W2["quislings"] = "default";
	W2["quivering"] = "sleaze";
	W2["radiation"] = "hot";
	W2["refrigerator"] = "cold";
	W2["rending"] = "default";
	W2["reprobates"] = "sleaze";
	W2["revenants"] = "spooky";
	W2["rot"] = "stench";
	W2["sacrifice"] = "default";
	W2["sauna"] = "hot";
	W2["sebum"] = "sleaze";
	W2["shadow"] = "spooky";
	W2["snow"] = "cold";
	W2["stink"] = "stench";
	W2["terror"] = "spooky";
	W2["thermite"] = "hot";
	W2["torpor"] = "cold";
	W2["torture"] = "default";
	W2["trash"] = "stench";
	W2["triglyceride"] = "sleaze";
	W2["ugliness"] = "default";
	W2["undead"] = "spooky";
	W2["underwear"] = "sleaze";
	W2["unwarming"] = "cold";
	W2["uranium"] = "hot";
	W2["urine"] = "stench";
	W2["vampires"] = "spooky";
	W2["vavavavoom"] = "sleaze";
	W2["veinfreezing"] = "cold";
	W2["vivisection"] = "default";
	W2["volcano"] = "hot";
	W2["vomit"] = "stench";
	W2["waste"] = "stench";
	W2["wasting"] = "default";
	W2["waterbed"] = "sleaze";
	W2["winter"] = "cold";
	W2["woodfire"] = "hot";
	W2["wraith"] = "spooky";
	W2["xenocoprophagy"] = "stench";
	W2["xenoglossia"] = "spooky";
	W2["xenophiles"] = "sleaze";
	W2["xray"] = "default";
	W2["xylophoneburning"] = "hot";
	W2["xylophonechilling"] = "cold";
	W2["yakbutter"] = "sleaze";
	W2["yellowedbone"] = "spooky";
	W2["yetis"] = "cold";
	W2["yuckiness"] = "stench";
	W2["yuckylooking"] = "default";
	W2["yulelog"] = "hot";
	W2["zamboni"] = "cold";
	W2["zealots"] = "default";
	W2["zincsmelting"] = "hot";
	W2["zombie"] = "spooky";
	W2["zootsuit"] = "sleaze";
	W2["zymurgy"] = "stench";
}

// ---------- reference data ----------

void data_init() {
	ELEMS[0] = "hot"; ELEMS[1] = "cold"; ELEMS[2] = "stench"; ELEMS[3] = "spooky"; ELEMS[4] = "sleaze"; ELEMS[5] = "default";
	GEM["default"] = "Hell diamond"; GEM["hot"] = "Hell ruby"; GEM["cold"] = "Hell sapphire";
	GEM["stench"] = "Hell emerald"; GEM["spooky"] = "Hell hematite"; GEM["sleaze"] = "Hell amethyst";
	foreach e, g in GEM { GEMELEM[g] = e; }
	TUBFX["Hot Tub"] = "Waters of Acheron";          TUBGIVES["Hot Tub"] = "spooky,cold";
	TUBFX["Cold Tub"] = "Waters of Lethe";           TUBGIVES["Cold Tub"] = "stench,sleaze";
	TUBFX["Stench Tub"] = "Waters of Pyriphlegethon"; TUBGIVES["Stench Tub"] = "hot,spooky";
	TUBFX["Spooky Tub"] = "Waters of Styx";          TUBGIVES["Spooky Tub"] = "sleaze,cold";
	TUBFX["Sleaze Tub"] = "Waters of Cocytus";       TUBGIVES["Sleaze Tub"] = "stench,hot";
	words_init();
}

string elem_of(string name) {
	string[int] w = split_string(name, " ");
	if (count(w) != 3) return "";
	string a = W1[norm(w[0])];
	string b = W2[norm(w[1])];
	if (a == "" || b == "") return "";
	string[int] ra = split_string(a, ",");
	string found = "";
	int n = 0;
	foreach i, r in ra {
		if (contains_text("," + b + ",", "," + r + ",")) { found = r; n += 1; }
	}
	return n == 1 ? found : "";
}

string code_of(string name) {
	string[int] w = split_string(name, " ");
	string c = "";
	foreach i, s in w { if (length(s) > 0) c = c + to_upper_case(char_at(s, 0)); }
	return c;
}

string cap(string e) { return to_upper_case(char_at(e, 0)) + substring(e, 1); }
string elem_label(string e) { return e == "default" ? "plain" : e; }

// ---------- reading accessible mode ----------

// size of a copy's fight list (characters between its two headings): the labyrinth only grows, so
// the copy with the longer list is the newer one
int fight_span(string raw) {
	int a = index_of(raw, "Hellish Area to Fight");
	int b = index_of(raw, "Points of Interest");
	if (a < 0 || b < a) return 0;
	return b - a;
}

// the first of these files that exists, or "" if none does
string read_first(string base) {
	string[int] names;
	names[0] = base;
	names[1] = "data/" + base;
	names[2] = "scripts/" + base;
	foreach i, f in names {
		buffer b = file_to_buffer(f);
		if (length(b) > 1000) return b.to_string();
	}
	return "";
}

string COPY_USED = "";

boolean load_lab() {
	string own = read_first("crimbo26_accessible.txt");
	string shared = read_first("crimbo26_accessible_shared.txt");
	string raw = "";
	if (fight_span(own) > 0 && fight_span(own) >= fight_span(shared)) { raw = own; COPY_USED = "your own copy (crimbo26_accessible.txt)"; }
	else if (fight_span(shared) > 0) { raw = shared; COPY_USED = "the shared copy that came with the script (crimbo26_accessible_shared.txt)" + (fight_span(own) > 0 ? ", which lists more rooms than yours" : ""); }
	if (raw == "") {
		warn("Couldn't read a copy of the labyrinth. Install with git checkout (it brings crimbo26_accessible_shared.txt), or copy the labyrinth's accessible mode (select all, copy) into a text file called crimbo26_accessible.txt in KoLmafia's data folder, then run this again.");
		return false;
	}
	string[int] lines = split_string(raw, "\n");
	matcher mt = create_matcher("^\\s+|\\s+$", "");
	matcher mf = create_matcher("^The (.+?) \\((\\d+)\\) at (-?\\d+), ?(-?\\d+)$", "");
	matcher mp = create_matcher("^(?:(.+?), in )?The (.+?) at (-?\\d+), ?(-?\\d+)$", "");
	matcher mh = create_matcher("^(.+?) \\((\\d+)\\)$", "");
	boolean[string] keep;
	keep["Accursed Oven"] = true; keep["Gem Vein"] = true; keep["Giant Vein of Gems"] = true; keep["Helletype Terminal"] = true;
	keep["Hot Tub"] = true; keep["Cold Tub"] = true; keep["Stench Tub"] = true; keep["Spooky Tub"] = true; keep["Sleaze Tub"] = true;
	keep["Pile of Hot Gems"] = true; keep["Pile of Cold Gems"] = true; keep["Pile of Stench Gems"] = true;
	keep["Pile of Spooky Gems"] = true; keep["Pile of Sleaze Gems"] = true; keep["Portals"] = true;
	string section = "";
	string kind = "";
	foreach i, rl in lines {
		string ln = replace_all(reset(mt, rl), "");
		if (ln == "") continue;
		if (ln == "Hellish Area to Fight") { section = "fight"; continue; }
		if (ln == "Points of Interest") { section = "poi"; continue; }
		if (ln == "Places to Dig") { section = "dig"; continue; }
		if (section == "fight") {
			mf = reset(mf, ln);
			if (find(mf)) {
				string nm = group(mf, 1);
				int x = to_int(group(mf, 3));
				int y = to_int(group(mf, 4));
				FIGHT[count(FIGHT)] = new place("fight", nm, x, y, code_of(nm), elem_of(nm), iabs(x) + iabs(y));
			}
			continue;
		}
		if (section == "poi") {
			mp = reset(mp, ln);
			if (find(mp)) {
				if (!(keep contains kind)) continue;
				string nm = group(mp, 2);
				int x = to_int(group(mp, 3));
				int y = to_int(group(mp, 4));
				POI[count(POI)] = new place(kind, nm, x, y, code_of(nm), elem_of(nm), iabs(x) + iabs(y));
				continue;
			}
			mh = reset(mh, ln);
			if (find(mh)) kind = group(mh, 1);
		}
	}
	if (count(FIGHT) < 100) {
		warn("Read " + COPY_USED + " but found only " + count(FIGHT) + " fight areas. Is it a copy of accessible mode?");
		return false;
	}
	return true;
}

// the game's own list of used-up and hidden places (what accessible mode leaves out)
void load_spent() {
	string page = visit_url("crimbo26.php", false);
	matcher ms = create_matcher("\"since\":(\\d+)", page);
	if (!find(ms)) { warn("Couldn't read the labyrinth page, so used-up places can't be skipped this run."); return; }
	string upd = visit_url("crimbo26.php?action=updates&since=" + group(ms, 1), false);
	buffer ub;
	ub.append(upd);
	buffer_to_file(ub, "crimbo26_updates.json");
	int at = index_of(upd, "\"spent\"");
	say("Game's update reply: " + length(upd) + " characters" + (at >= 0 ? "; it starts its used-up list with: " + substring(upd, at, min(length(upd), at + 80)) : "; no used-up list in it") + " (saved as crimbo26_updates.json).");
	int n = 0;
	string[int] keys;
	keys[0] = "spent"; keys[1] = "acchidden";
	foreach k, key in keys {
		matcher ml = create_matcher("\"" + key + "\"\\s*:\\s*\\[([^\\]]*)\\]", upd);
		if (!find(ml)) continue;
		string[int] nums = split_string(group(ml, 1), ",");
		foreach j, t in nums {
			matcher mt = create_matcher("(\\d+)", t);
			if (!find(mt)) continue;
			int i = to_int(group(mt, 1));
			SPENT[(i % 1333 - 666) + "," + (i / 1333 - 666)] = true;
			n += 1;
		}
	}
	say("The game lists " + n + " places as used up or hidden right now; the script skips them.");
}

int count_kind(string k) { int n = 0; foreach i, p in POI { if (p.kind == k) n += 1; } return n; }

// ---------- game state ----------

boolean is_leave(string txt) {
	string t = to_lower_case(txt);
	string[int] w;
	w[0] = "leave"; w[1] = "walk away"; w[2] = "back away"; w[3] = "never mind"; w[4] = "nevermind"; w[5] = "alas";
	w[6] = "not now"; w[7] = "go back"; w[8] = "forget it"; w[9] = "ignore"; w[10] = "move on"; w[11] = "step away";
	w[12] = "turn back"; w[13] = "exit"; w[14] = "later";
	foreach i, s in w { if (contains_text(t, s)) return true; }
	return false;
}

// the option to take: one whose text has `want` in it; if not strict, else the first that isn't a way out
int choose_option(string want, boolean strict) {
	string[int] opts = available_choice_options();
	foreach n, txt in opts {
		if (want != "" && contains_text(to_lower_case(txt), want)) return n;
	}
	if (strict) return 0;
	foreach n, txt in opts {
		if (!is_leave(txt)) return n;
	}
	return 0;
}

boolean take_leave() {
	if (!handling_choice()) return true;
	string[int] opts = available_choice_options();
	foreach n, txt in opts {
		if (is_leave(txt)) { run_choice(n); return !handling_choice(); }
	}
	return false;
}

void leave_poi() {
	visit_url("crimbo26.php?action=leave", false);
	if (handling_choice() && !take_leave()) halt("A choice is still open after leaving a point of interest; finish it in the browser.");
}

void clear_state() {
	if (current_round() > 0) { warn("Finishing an open fight first."); run_combat(); }
	if (handling_choice()) leave_poi();
}

// open a point of interest and take the option containing `want`
string visit_poi(place p, string want, boolean strict) {
	if (HALT) return "";
	clear_state();
	if (HALT) return "";
	string page = visit_url("crimbo26.php?action=poi&pos=" + pos(p) + "&page=1", false);
	if (!handling_choice()) {
		mark_used(p);
		save_page(page);
		note("Nothing opened at " + where(p) + " (" + p.kind + ")" + (contains_text(page, "The Hell Labyrinth") ? ": the game showed the map instead, so it's probably used up" : ""));
		STOPS += 1;
		if (OPENED == 0 && STOPS >= 6) halt("Six points of interest in a row didn't open and none has opened this run, so the link may have changed: send crimbo26_lastpage.html.");
		if (STOPS >= 15) halt("Fifteen points of interest in a row didn't open (used up?). Get a newer copy of the labyrinth (git update, or copy accessible mode into crimbo26_accessible.txt again), then rerun.");
		return "";
	}
	STOPS = 0;
	OPENED += 1;
	int n = choose_option(want, strict);
	if (n == 0) {
		save_page(page);
		note("No '" + want + "' option at " + where(p) + " (" + p.kind + "); left it");
		take_leave();
		leave_poi();
		mark_used(p);
		return "";
	}
	string res = run_choice(n);
	mark_used(p);
	leave_poi();
	return res;
}

int MISMATCH = 0;
int CHOIRN = 0;   // Hell's Bell Choir demons fought this run

// the Hell's Bell Choir (workshed) replaces a monster with one of these; they belong to no room letter
string CHOIR = "|knife-faced demon|vibrating demon|collector demon|boozehound demon|abdominous demon|overdressed demon|attentive demon|";
boolean is_choir(string mon) { return contains_text(CHOIR, "|" + to_lower_case(mon) + "|"); }

// under c26f_mpLow (40) MP: restore to at least c26f_mpRestore (100); stop if MP can't get back over the low mark
boolean mp_ok() {
	int low = pint("c26f_mpLow", 40);
	int want = pint("c26f_mpRestore", 100);
	if (my_mp() >= low) return true;
	int before = my_mp();
	restore_mp(want);
	if (my_mp() < low) { halt("MP is " + my_mp() + " and couldn't be restored to " + want + " (check KoLmafia's MP recovery settings)."); return false; }
	if (my_mp() < want) warn("MP only reached " + my_mp() + " of the " + want + " wanted.");
	else say("MP was " + before + "; restored to " + my_mp() + ".");
	return true;
}

boolean fight_in(place p) {
	if (HALT) return false;
	clear_state();
	if (HALT) return false;
	if (have_effect($effect[Beaten Up]) > 0) { halt("You're Beaten Up."); return false; }
	if (my_inebriety() > inebriety_limit()) { halt("You're overdrunk."); return false; }
	if (my_hp() < my_maxhp() / 2 && !restore_hp(my_maxhp() * 4 / 5)) { halt("Couldn't restore HP before a fight."); return false; }
	if (!mp_ok()) return false;
	int t0 = my_turncount();
	string page = visit_url("crimbo26.php?action=adventure&pos=" + pos(p), false);
	boolean fought = false;
	if (current_round() > 0) { fought = true; page = run_combat(); }
	if (contains_text(page, "WINWINWIN") || my_turncount() > t0) fought = true;   // free fights don't spend a turn
	if (!fought) {
		if (handling_choice()) { take_leave(); leave_poi(); }
		save_page(page);
		STOPS += 1;
		note("No fight started at " + where(p));
		if (STOPS >= 2) halt("Two fights in a row didn't start, so crimbo26.php?action=adventure may be the wrong link: send data/crimbo26_lastpage.html.");
		return false;
	}
	STOPS = 0;
	// every labyrinth monster's name starts with its room letter (Anti-Angel A ... Zippergut Z), so the
	// monster fought shows whether the fight was in the room asked for. (KoLmafia doesn't update
	// lastAdventureTrail for labyrinth fights, so that can't be used.)
	string mon = get_property("lastEncounter");
	if (is_choir(mon)) CHOIRN += 1;   // a Choir replacement, not a wrong room
	else if (mon != "") {
		string letter = to_upper_case(char_at(mon, 0));
		if (contains_text(p.code, letter)) MISMATCH = 0;
		else {
			MISMATCH += 1;
			warn("That fight was against " + mon + ", who doesn't belong to " + where(p) + " (" + p.code + ").");
			if (MISMATCH >= 3) halt("Three fights in a row were against monsters that don't belong to the room asked for; the fight link may be landing somewhere else.");
		}
	}
	if (have_effect($effect[Beaten Up]) > 0) halt("You got Beaten Up.");
	return true;
}

int keep_turns() { return pint("c26f_keepTurns", 0); }
boolean turns_left() { return !HALT && my_adventures() > keep_turns(); }

// days since 1 Jan 1970 for a calendar date (works for any year this century)
int dfc(int y, int m, int d) {
	if (m <= 2) y -= 1;
	int era = y / 400;
	int yoe = y - era * 400;
	int mp = (m + 9) % 12;
	int doy = (153 * mp + 2) / 5 + d - 1;
	int doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
	return era * 146097 + doe - 719468;
}
int ymd_days(string s) { return dfc(to_int(substring(s, 0, 4)), to_int(substring(s, 4, 6)), to_int(substring(s, 6, 8))); }
int days_left() { return max(1, ymd_days(pstr("c26f_endDate", "20270105")) - ymd_days(today_to_string()) + 1); }
int goal() { return pint("c26f_gemGoal", 11111); }

// gems held when the script first ran today (KoLmafia clears _ settings at rollover)
int day_start(string e) {
	string p = "_c26f_start_" + e;
	if (get_property(p) == "") set_property(p, to_string(gems(GEM[e])));
	return to_int(get_property(p));
}
int per_day(string e) {
	int left = max(0, goal() - day_start(e));
	return (left + days_left() - 1) / days_left();
}
int target_for(string e) {
	int fixed = pint("c26f_gemTarget", 0);
	if (fixed > 0) return fixed;
	return min(goal(), day_start(e) + per_day(e));
}
int deficit(string e) { return max(0, target_for(e) - gems(GEM[e])); }

// ---------- phase 0: free steps (nothing is bought) ----------

void p0_grimoires() {
	string[int] sins;
	sins[0] = "Wrath"; sins[1] = "Greed"; sins[2] = "Lust"; sins[3] = "Pride"; sins[4] = "Sloth"; sins[5] = "Envy"; sins[6] = "Gluttony";
	foreach i, s in sins {
		item book = to_item("Grimoire of " + s);
		skill sk = to_skill(s + " Enthusiast");
		if (book == $item[none] || item_amount(book) == 0) continue;
		if (sk != $skill[none] && have_skill(sk)) continue;
		if (user_confirm("Read your Grimoire of " + s + " to learn " + s + " Enthusiast? It becomes the used copy (a different item), and an unread one sells for a lot, so keep a second copy if you have one.")) {
			use(1, book);
			if (sk != $skill[none] && have_skill(sk)) good("Learned " + s + " Enthusiast."); else warn("Used the Grimoire of " + s + "; check the result.");
		}
	}
}

void p0_lockboxes() {
	item key = to_item("old infernal key");
	item box = to_item("old infernal lockbox");
	if (key == $item[none] || box == $item[none]) return;
	int keepk = display_amount(key) > 0 ? 0 : 1;
	int keepb = display_amount(box) > 0 ? 0 : 1;
	int n = min(item_amount(key) - keepk, item_amount(box) - keepb);
	if (n <= 0) return;
	use(n, box);
	good("Opened " + n + " old infernal lockbox" + (n > 1 ? "es" : "") + " (kept one key and one box for your collection unless your display case has them).");
}

// chicken vapor: optional (c26f_vapor), +5 adventures once a day. Uses one you already hold, keeping
// one for your collection unless your display case has one. It never buys one.
void p0_vapor() {
	item vapor = to_item("chicken vapor");
	if (!pbool("c26f_vapor", false) || vapor == $item[none] || get_property("_c26f_vaporDone") == "true") return;
	int keep = display_amount(vapor) > 0 ? 0 : 1;
	if (item_amount(vapor) <= keep) { say("Chicken vapor: no spare one to use (buy one by hand if you want it)."); return; }
	int a0 = my_adventures();
	use(1, vapor);
	set_property("_c26f_vaporDone", "true");
	if (my_adventures() > a0) good("Chicken vapor: +" + (my_adventures() - a0) + " adventures.");
	else warn("Used a chicken vapor but got no adventures (already used one today?).");
}

// ---------- phase 1: gems ----------

int P1_T0 = 0;
int p1_spent() { return my_turncount() - P1_T0; }
boolean p1_ok() { int cap = pint("c26f_gemTurns", 0); return turns_left() && (cap <= 0 || p1_spent() < cap); }

int est_req(int man) { return 3 + man / 25; }

boolean has_res_from_tub(string e) {
	foreach k, fx in TUBFX {
		effect f = to_effect(fx);
		if (f != $effect[none] && have_effect(f) > 0 && contains_text("," + TUBGIVES[k] + ",", "," + e + ",")) return true;
	}
	return false;
}

boolean bathe(string kind) {
	place[int] c;
	foreach i, p in POI { if (p.kind == kind && !in_pocket(p) && !used_today(p)) c[count(c)] = p; }
	if (count(c) == 0) return false;
	sort c by -value.man;   // further out = stronger
	effect f = to_effect(TUBFX[kind]);
	int tries = 0;
	foreach i, t in c {
		if (tries >= 3 || HALT) break;
		tries += 1;
		string res = visit_poi(t, "", false);
		if (f != $effect[none] && have_effect(f) > 0) {
			good(kind + " at " + where(t) + ": " + TUBFX[kind] + " for " + have_effect(f) + " turns.");
			return true;
		}
		note(kind + " at " + where(t) + " gave no " + TUBFX[kind]);
	}
	return false;
}

void res_buffs() {
	string[int] buffs;
	buffs[0] = "Elemental Saucesphere"; buffs[1] = "Astral Shell";
	foreach i, b in buffs {
		skill sk = to_skill(b);
		effect ef = to_effect(b);
		if (sk == $skill[none] || ef == $effect[none] || !have_skill(sk) || have_effect(ef) > 0) continue;
		if (!mp_ok()) return;
		use_skill(1, sk);
	}
}

void p1_giant() {
	if (get_property("_c26f_giantDone") == "true") { say("Giant Vein: already taken today."); return; }
	// diamonds first while behind (no gem piles give them), else the gem furthest behind, else the scarcest
	string best = "";
	if (deficit("default") > 0) best = "default";
	if (best == "") {
		int most = 0;
		foreach i, e in ELEMS { if (deficit(e) > most) { most = deficit(e); best = e; } }
	}
	if (best == "") {
		int low = 999999999;
		foreach i, e in ELEMS { int g = gems(GEM[e]); if (g < low) { low = g; best = e; } }
	}
	place[int] c;
	foreach i, p in POI { if (p.kind == "Giant Vein of Gems" && p.elem == best && !in_pocket(p) && !used_today(p)) c[count(c)] = p; }
	sort c by -value.man;   // furthest first: probably the least visited
	int tries = 0;
	foreach i, p in c {
		if (tries >= 3 || !p1_ok()) break;
		int before = gems(GEM[best]);
		tries += 1;
		string res = visit_poi(p, "take", true);
		if (res == "") continue;
		int got = gems(GEM[best]) - before;
		if (got > 0) {
			good("Giant Vein at " + where(p) + ": +" + got + " " + GEM[best] + ".");
			note("Giant Vein " + where(p) + ": +" + got + " " + GEM[best]);
			set_property("_c26f_giantDone", "true");
			return;
		}
		// "You already experienced a bonanza today. Let someone else have a chance."
		if (contains_text(res, "already experienced a bonanza") || contains_text(res, "already") || contains_text(res, "today")) {
			say("Giant Vein: you've already had your bonanza today, so moving on to gem piles.");
			note("Giant Vein: already taken today");
			set_property("_c26f_giantDone", "true");
			return;
		}
		note("Giant Vein " + where(p) + " gave nothing (empty?)");
	}
}

void p1_piles(string e) {
	if (deficit(e) <= 0 || !p1_ok()) return;
	string mod = cap(e) + " Resistance";
	res_buffs();
	maximize(e + " resistance, -tie", false);
	if (!has_res_from_tub(e)) {
		foreach k, gives in TUBGIVES {
			if (!p1_ok() || has_res_from_tub(e)) break;
			if (contains_text("," + gives + ",", "," + e + ",")) bathe(k);
		}
		maximize(e + " resistance, -tie", false);
	}
	int r = to_int(numeric_modifier(mod));
	say(cap(e) + " resistance now " + r + " (piles pay about twice what they need).");
	place[int] c;
	foreach i, p in POI {
		if (p.kind != "Pile of " + cap(e) + " Gems" || used_today(p)) continue;
		int need = in_pocket(p) ? 51 : est_req(p.man);
		if (in_pocket(p) && !pbool("c26f_pockets", false)) continue;
		if (need <= r) c[count(c)] = p;
	}
	sort c by -value.man;   // biggest piles you can handle first
	int misses = 0;
	foreach i, p in c {
		if (!p1_ok() || deficit(e) <= 0 || misses >= 6) break;
		int fail = pint("_c26f_pileFail_" + e, 99999);
		if (!in_pocket(p) && p.man >= fail) continue;
		int before = gems(GEM[e]);
		string res = visit_poi(p, "pick", true);
		int got = gems(GEM[e]) - before;
		if (res == "") { misses += 1; continue; }
		if (got > 0) { good("Pile at " + where(p) + ": +" + got + " " + GEM[e] + "."); note("Pile " + where(p) + ": +" + got + " " + GEM[e]); }
		else if (in_pocket(p)) {
			warn("Pocket pile at " + where(p) + " gave nothing (not reachable, or under 51 " + cap(e) + " resistance?).");
		} else {
			set_property("_c26f_pileFail_" + e, to_string(p.man));
			warn("Pile at " + where(p) + " gave nothing (too little " + cap(e) + " resistance?); trying nearer ones.");
		}
	}
}

void p1_veins(string e) {
	if (deficit(e) <= 0 || !p1_ok()) return;
	place[int] c;
	foreach i, p in POI { if (p.kind == "Gem Vein" && p.elem == e && (!in_pocket(p) || pbool("c26f_pockets", false)) && !used_today(p)) c[count(c)] = p; }
	sort c by value.man;
	int dry = 0;
	foreach i, p in c {
		if (!p1_ok() || deficit(e) <= 0 || dry >= 6) break;
		int before = gems(GEM[e]);
		string res = visit_poi(p, "mine", true);
		int got = gems(GEM[e]) - before;
		if (got > 0) { dry = 0; note("Vein " + where(p) + ": +" + got + " " + GEM[e]); }
		else dry += 1;
	}
	if (dry >= 6) warn("Six " + elem_label(e) + " gem veins in a row gave nothing; moving on.");
}

// one bath in each tub kind that isn't already active, before any piles: each gives two
// resistances for 100 turns, so the five together raise every element
void p1_tubs() {
	if (!pbool("c26f_tubsFirst", true)) return;
	boolean need = false;
	foreach i, e in ELEMS { if (e != "default" && deficit(e) > 0) need = true; }
	if (!need) return;
	foreach k, fx in TUBFX {
		if (!p1_ok()) break;
		effect f = to_effect(fx);
		if (f != $effect[none] && have_effect(f) > 0) continue;
		bathe(k);
	}
}

void phase1() {
	head("Phase 1: gems up to today's share of " + goal() + " each (" + days_left() + " days left)");
	P1_T0 = my_turncount();
	cli_execute("checkpoint");
	p1_giant();
	p1_tubs();
	// elemental gems: buffs, maximizer, then piles (a tub only if one is still missing), biggest shortfall first
	string[int] order;
	foreach i, e in ELEMS { if (e != "default") order[count(order)] = e; }
	sort order by -deficit(value);
	foreach i, e in order { p1_piles(e); }
	cli_execute("outfit checkpoint");
	// whatever is still short, diamonds included: gem veins
	string[int] order2;
	foreach i, e in ELEMS { order2[count(order2)] = e; }
	sort order2 by -deficit(value);
	foreach i, e in order2 { p1_veins(e); }
	string line = "";
	foreach i, e in ELEMS { line = line + (line == "" ? "" : ", ") + gems(GEM[e]) + "/" + target_for(e) + " " + GEM[e]; }
	say("Gems now (have/today's target): " + line + ". Phase 1 spent " + p1_spent() + " adventures.");
}

// ---------- phase 2: uniques ----------

void p2_terminal() {
	string word = pstr("c26f_terminal", "RANDOM");
	if (word == "" || to_lower_case(word) == "none" || get_property("_c26f_terminalDone") == "true" || !turns_left()) return;
	place t;
	boolean found = false;
	foreach i, p in POI { if (p.kind == "Helletype Terminal") { t = p; found = true; } }
	if (!found) return;
	clear_state();
	string page = visit_url("crimbo26.php?action=poi&pos=" + pos(t) + "&page=1", false);
	set_property("_c26f_terminalDone", "true");
	if (!handling_choice()) { say("Helletype Terminal: not open to you today (already used?)."); return; }
	matcher mi = create_matcher("<input([^>]*)>", page);
	string field = "";
	while (find(mi)) {
		string attrs = group(mi, 1);
		if (contains_text(to_lower_case(attrs), "text")) {
			matcher mn = create_matcher("name=[\"']?(\\w+)", attrs);
			if (find(mn)) { field = group(mn, 1); break; }
		}
	}
	int opt = choose_option("enter", true);
	if (field == "" || opt == 0) { save_page(page); warn("Couldn't find the Helletype Terminal's text box; type " + word + " there yourself."); take_leave(); leave_poi(); return; }
	string res = visit_url("choice.php?pwd=" + my_hash() + "&whichchoice=" + last_choice() + "&option=" + opt + "&" + field + "=" + url_encode(word), true);
	if (contains_text(res, "hums in approval")) good("Helletype Terminal accepted " + word + ".");
	else warn("Helletype Terminal didn't accept " + word + ".");
	note("Terminal: " + word + (contains_text(res, "hums in approval") ? " accepted" : " refused"));
	leave_poi();
}

void p2_oven() {
	item flour = to_item("accursed flour");
	item fruit = to_item("accursed fruit");
	item pud = to_item("Lilith's pudding");
	if (flour == $item[none] || fruit == $item[none]) return;
	int n = min(3, min(item_amount(flour), item_amount(fruit)));
	if (n <= 0) return;
	place[int] c;
	foreach i, p in POI { if (p.kind == "Accursed Oven" && !in_pocket(p)) c[count(c)] = p; }
	sort c by value.man;
	if (count(c) == 0) return;
	for k from 1 to n {
		if (!turns_left()) break;
		int before = item_amount(pud);
		visit_poi(c[0], "", false);
		if (item_amount(pud) > before) good("Cooked a Lilith's pudding at " + where(c[0]) + ".");
		else { warn("The oven at " + where(c[0]) + " didn't give a pudding."); break; }
	}
}

// bold letters: the first three letters of your character name (the game bolds and pulses those
// monsters' first letters; they drop Hell gems). Digits and other characters are skipped (a guess
// for names that have them); repeated letters count once. c26f_boldLetters overrides.
string BOLD = "";
string bold_letters() {
	if (BOLD != "") return BOLD;
	string src = pstr("c26f_boldLetters", my_name());
	matcher m = create_matcher("[A-Za-z]", src);
	int taken = 0;
	string out = "";
	while (taken < 3 && find(m)) {
		string ch = to_upper_case(group(m, 0));
		taken += 1;
		if (!contains_text(out, ch)) out = out + ch;
	}
	BOLD = out;
	return BOLD;
}
string bold_list() {
	string b = bold_letters();
	if (length(b) == 0) return "none";
	string out = "";
	for k from 0 to length(b) - 1 { out = out + (k == 0 ? "" : (k == length(b) - 1 ? " and " : ", ")) + char_at(b, k); }
	return out;
}

int bold_count(place p) {
	string b = bold_letters();
	int n = 0;
	for k from 0 to 2 { if (contains_text(b, char_at(p.code, k))) n += 1; }
	return n;
}

// estimated chance of a Hell gem per fight in a room. Each of your letters in the room makes about a
// third of its fights bold; bold monsters dropped a gem in about 27% of fights near 0,0 and 49% at
// 225 steps out (Hell sheet, 17 Dec: 426 gems in 1,384 bold fights, 2 in 1,203 non-bold), roughly
// 0.236 + 0.0011 a step. Beyond c26f_boldFar steps no further gain is assumed (a guess: the log
// stops at 226 steps).
float gem_chance(place p) {
	int far = pint("c26f_boldFar", 250);
	float rate = 0.236 + 0.0011 * min(p.man, far);
	return bold_count(p) * rate / 3.0;
}
// sort key: best gem chance first, further out breaking ties
float gem_rank(place p) { return gem_chance(p) + p.man / 10000000.0; }
boolean rank_near() { return pstr("c26f_boldRank", "gems") == "near"; }
int pct(float f) { return to_int(f * 100.0 + 0.5); }

void p2_drops() {
	int cap1 = pint("c26f_dropFights", 30);
	int total = 0;
	for k from 0 to 25 {
		if (!turns_left()) break;
		item it = to_item(12464 + k);
		if (it == $item[none] || owned(it) > 0) continue;
		string L = substring("ABCDEFGHIJKLMNOPQRSTUVWXYZ", k, k + 1);
		place[int] c;
		foreach i, p in FIGHT { if (char_at(p.code, 2) == L && p.elem == "default" && !in_pocket(p)) c[count(c)] = p; }
		if (count(c) == 0) { foreach i, p in FIGHT { if (char_at(p.code, 2) == L && !in_pocket(p)) c[count(c)] = p; } }
		if (rank_near()) sort c by value.man - 1000 * bold_count(value);   // most bold letters, then nearest
		else sort c by -gem_rank(value);   // best gem chance while you wait for the drop
		if (count(c) == 0) continue;
		place room = c[0];
		say("Looking for " + it.name + " in " + where(room) + ".");
		int f = 0;
		while (f < cap1 && turns_left() && item_amount(it) == 0) {
			if (!fight_in(room)) break;
			f += 1;
			total += 1;
		}
		if (item_amount(it) > 0) { good("Got " + it.name + " after " + f + " fights."); note(it.name + ": got it in " + f + " fights"); }
		else note(it.name + ": not yet after " + f + " fights");
	}
	if (total > 0) say("Location drops: " + total + " fights.");
}

void p2_tubs() {
	if (!pbool("c26f_tubBuffs", true)) return;
	foreach k, fx in TUBFX {
		if (!turns_left()) break;
		effect f = to_effect(fx);
		if (f != $effect[none] && have_effect(f) > 0) continue;
		bathe(k);
	}
}

void phase2() {
	head("Phase 2: uniques");
	p2_terminal();
	p2_oven();
	p2_tubs();
	p2_drops();
}

// ---------- phase 3: bold fights ----------

// rooms for bold fights. "gems" (default): every room with at least all but one of your letters,
// best estimated gem chance first. "near": rooms with all your letters, nearest first (falls back
// to all but one if there are none).
place[int] deo_rooms() {
	boolean plain = pstr("c26f_deoArea", "plain") == "plain";
	place[int] c;
	int nb = length(bold_letters());
	if (nb == 0) return c;
	int need = rank_near() ? nb : max(1, nb - 1);
	foreach i, p in FIGHT {
		if (in_pocket(p) || bold_count(p) < need) continue;
		if (plain && p.elem != "default") continue;
		c[count(c)] = p;
	}
	if (count(c) == 0 && rank_near()) {
		foreach i, p in FIGHT {
			if (in_pocket(p) || bold_count(p) < max(1, nb - 1)) continue;
			if (plain && p.elem != "default") continue;
			c[count(c)] = p;
		}
	}
	if (rank_near()) sort c by value.man;
	else sort c by -gem_rank(value);
	return c;
}

void phase3() {
	head("Phase 3: bold fights (" + bold_list() + ") with your remaining turns");
	place[int] c = deo_rooms();
	if (count(c) == 0) { warn("No rooms with your bold letters (" + bold_list() + ") found."); return; }
	int[string] g0;
	foreach i, e in ELEMS { g0[e] = gems(GEM[e]); }
	int fights = 0;
	int most = my_adventures() + 30;   // free fights don't spend turns: stop eventually anyway
	foreach i, room in c {
		if (!turns_left() || fights >= most) break;
		say("Fighting in " + where(room) + " (" + room.code + ", " + elem_label(room.elem) + " area, " + room.man + " steps out, about " + pct(gem_chance(room)) + "% gem chance a fight).");
		int fails = 0;
		while (turns_left() && fights < most) {
			if (fight_in(room)) { fights += 1; fails = 0; }
			else { fails += 1; if (fails >= 2) break; }
		}
	}
	string line = "";
	foreach i, e in ELEMS { int d = gems(GEM[e]) - g0[e]; if (d > 0) line = line + (line == "" ? "" : ", ") + "+" + d + " " + GEM[e]; }
	good("Bold fights: " + fights + (line == "" ? "" : "; gems " + line) + ".");
	note("Bold fights: " + fights);
}

// ---------- survey and main ----------

void by_hand() {
	say("<b>By hand</b> (this script buys nothing): A Demonic Store items, a chicken vapor if you want one, gems from the mall if you want them, and the One More Tower (363, -612) if you haven't had your attack there (perhaps only one per player, ever).");
}

void survey() {
	head("Crimbo 2026 farmer: what it read");
	say(count(FIGHT) + " fight areas and " + count(POI) + " points of interest from " + COPY_USED + ".");
	say("Giant Veins " + count_kind("Giant Vein of Gems") + ", gem veins " + count_kind("Gem Vein") + ", piles "
		+ (count_kind("Pile of Hot Gems") + count_kind("Pile of Cold Gems") + count_kind("Pile of Stench Gems") + count_kind("Pile of Spooky Gems") + count_kind("Pile of Sleaze Gems"))
		+ ", tubs " + (count_kind("Hot Tub") + count_kind("Cold Tub") + count_kind("Stench Tub") + count_kind("Spooky Tub") + count_kind("Sleaze Tub"))
		+ ", ovens " + count_kind("Accursed Oven") + ".");
	head("Gems: goal " + goal() + " of each by " + pstr("c26f_endDate", "20270105") + " (" + days_left() + " days including today)");
	int need = 0;
	foreach i, e in ELEMS {
		int d = deficit(e);
		need += d;
		say(GEM[e] + ": " + gems(GEM[e]) + ", today's target " + target_for(e) + " (" + per_day(e) + " a day)"
			+ (d > 0 ? " <font color=#d35400>" + d + " to go today</font>" : " <font color=#2e8b57>on pace</font>"));
	}
	say("Giant Vein today: " + (get_property("_c26f_giantDone") == "true" ? "taken" : "not yet") + ".");
	head("Uniques");
	string miss = "";
	for k from 0 to 25 {
		item it = to_item(12464 + k);
		if (it != $item[none] && owned(it) == 0) miss = miss + (miss == "" ? "" : ", ") + it.name;
	}
	say("Location drops you don't own: " + (miss == "" ? "none" : miss) + " (up to " + pint("c26f_dropFights", 30) + " fights each; they come in about 1 fight in 15).");
	string fx = "";
	foreach k, f in TUBFX { effect ef = to_effect(f); if (ef == $effect[none] || have_effect(ef) == 0) fx = fx + (fx == "" ? "" : ", ") + f; }
	say("Tub buffs not active: " + (fx == "" ? "none" : fx) + ".");
	say("Helletype Terminal entry today: " + (get_property("_c26f_terminalDone") == "true" ? "done" : pstr("c26f_terminal", "RANDOM")) + ".");
	by_hand();
	item bells = to_item("Hell's Bell Choir");
	if (bells != $item[none] && get_workshed() == bells)
		say("Your workshed is the Hell's Bell Choir: with its right three bells at 111 (attentive demon), each monster it replaces in the labyrinth becomes an attentive demon, which drops a Hell gem every time (Hell sheet), up to 66 a day. Set the bells by hand; the script doesn't touch them.");
	head("Bold rooms (your bold letters: " + bold_list() + ", from " + (get_property("c26f_boldLetters") == "" ? "your name " + my_name() : "c26f_boldLetters") + "; "
		+ (rank_near() ? "nearest rooms with all of them first" : "best estimated gem chance first") + ")");
	place[int] c = deo_rooms();
	int shown = 0;
	foreach i, p in c { if (shown < 5) say(where(p) + " " + p.code + ", " + elem_label(p.elem) + " area, " + p.man + " steps out, about " + pct(gem_chance(p)) + "% gem chance a fight"); shown += 1; }
	head("Turns");
	int gt = pint("c26f_gemTurns", 0);
	say("Adventures " + my_adventures() + ", keeping " + keep_turns() + ". Phase 1 may spend " + (gt <= 0 ? "as many as it needs" : "up to " + gt) + "; phase 3 takes whatever is left.");
	say("Rough phase 1 cost: piles pay about twice the resistance they need (so 80 a pile at 40 resistance); a gem vein pays 3-5, about 2-4 more with an infernal chisel. Hell diamonds have no piles, so they are the slow one.");
}

void main(string mode) {
	LAB = to_location("Endless Hell Labyrinth");
	data_init();
	if (to_item("Hell diamond") == $item[none]) {
		warn("Your KoLmafia doesn't know the Crimbo 2026 items. Update to a daily build from 15 Dec 2026 or later.");
		return;
	}
	if (!load_lab()) return;
	load_spent();
	survey();
	if (to_lower_case(mode) == "survey") {
		say("<b>Survey only: nothing was spent.</b> Run <b>call crimbo26_farm.ash go</b> to farm.");
		return;
	}
	if (!user_confirm("Start the Crimbo 2026 farm? Phase 0 opens lockboxes and asks before reading any new grimoire" + (pbool("c26f_vapor", false) ? ", and uses a spare chicken vapor" : "") + "; it buys nothing. Each later phase asks first.")) return;
	head("Phase 0: free steps");
	clear_state();
	p0_grimoires();
	p0_lockboxes();
	p0_vapor();
	if (!HALT && turns_left() && user_confirm("Phase 1: bring every Hell gem up to today's target (Giant Vein, resistance buffs, tubs, piles, veins" + (pint("c26f_gemTurns", 0) > 0 ? "; up to " + pint("c26f_gemTurns", 0) + " adventures" : "; no turn limit") + "; changes your gear while it works, then puts it back)?")) phase1();
	if (!HALT && turns_left() && user_confirm("Phase 2: Helletype entry, pudding, tub buffs and missing location drops (up to " + pint("c26f_dropFights", 30) + " fights each)?")) phase2();
	if (!HALT && turns_left() && user_confirm("Phase 3: spend your remaining " + (my_adventures() - keep_turns()) + " adventures fighting in rooms with your bold letters (" + bold_list() + "), " + (rank_near() ? "nearest first" : "best gem chance first") + "?")) phase3();
	head("Done");
	if (HALT) warn("Stopped early: " + HALTWHY);
	foreach i, s in LOG { say(s); }
	if (CHOIRN > 0) say("Hell's Bell Choir demons fought: " + CHOIRN + ".");
	say("Adventures left: " + my_adventures() + ".");
	by_hand();
}
