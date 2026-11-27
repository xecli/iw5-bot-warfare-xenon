# Writes scriptdata/clantags.txt: 300 clan tags for the bots (CodXe gives about 3 in 4 bots one, see README).
#
# Rules of the game (Modern Warfare 3 TU24, read in the executable, see README "Clan tags"):
# - at most 4 characters (the clan tag keyboard takes 5 with the closing zero; the server keeps 4: I_strncpyz 5);
# - not allowed in a tag: ^ { } @ and characters the game cannot show; tags whose text without spaces is IW, 1W,
#   lW or lw are kept for the developers;
# - a line starting with # is a note in clantags.txt, so no tag starts with #;
# - the userinfo string cannot carry \ " ; (CodXe drops them).
# Every tag is checked against these rules below.
#
# Sources. The aim was tags people ask for or share on Reddit and similar forums. Reddit could not be read from
# here (www.reddit.com and old.reddit.com refused automated requests, and web searches limited to reddit.com gave no
# Reddit pages), so the tags come from these public pages instead:
# - SOURCE_TEAMS: tags of real Call of Duty teams and clans named on
#     https://en.wikipedia.org/wiki/Call_of_Duty_Championship (team names, written the way their tags are shown)
#     https://steamcommunity.com/groups/clan_tag/comments ([VSS], [TAG])
#     https://steamcommunity.com/app/42690/discussions/0/611702631239640848 (MW3 2011 thread: [FoNe])
# - SOURCE_NAMES: initials of clan names from https://actuallygoodteamnames.com/clan-names-for-cod/
#     (e.g. "Own the Night" -> OtN, "Radical Angry Stealth Hooligans" -> RASH, as given on the page)
# - STYLE: tags written in the styles those pages and https://www.exitlag.com/blog/best-call-of-duty-names/ and
#     https://theglobalgaming.com/call-of-duty/best-clan-names describe (short words, initials, numbers, xXx-style,
#     mixed case, a few symbols). These are written for this list, not copied from one page.
# Nothing here is a real person's gamertag.
import os, random

SOURCE_TEAMS = """FaZe EnVy nV OpTc coL StB dE REV Pro SPY eLv FAB LG RISE EG TK eU 100T E6 DAL ATL CHI LDN LAT ROKR SEA
TX NYSL TOR VAN BOS MIA LV RUH GM SK CRS EF STR8 KOI C9 G2 VSS TAG FoNe RN FI STK OGTX SUB ULT HUNT RAV""".split()

SOURCE_NAMES = """DMM DoZ UH PP CBH ZS SF CCC PW BA ZU LSS TCC CWC OPS DR AA TD CR VA ItG GW OtN CAGE KSK INTL CS TT
IA DM CAMO RO ED IS TH RR ToR RoZ TRF RKG ZN RASH WR OoS WP US HT BLD FL CoD""".split()

STYLE = """xXx iLL Rx TmG oV VoV eZ GG gg MLG NoS SnD QS QSc 420 1337 360 2Ez $$$ !!! ~*~ <3 xD XD Dad MoM Bro
GOAT Pain Ruin KILL Dead Bang BOOM Ammo Fury RAGE Rekt PWND n00b LoL Lmao Ayy YOLO Hype SwAg Blz FiRE ICE Frst
Wolf Hawk Lion Bear Dawg Goon Zen ZERO One 1 2K K9 B4 V2 X1 T3 R6 MW3 XBL Live 360x Mw3 SnPr Qk Ty Tx
Elit Ace ACE Vex VeX Nyx Rxn Opz OPZ Alfa Brvo Echo Ghst GHST Spec SPEC Tac TAC Op Ops Sqd SQD Wrz Unit UNIT Red
RED Blu BLU Gld GLD Blk BLK Wht Grn Prpl Neo NEO Rad Sly Hex HEX Vibe Myth MYTH Saga Lux Nova NOVA Volt Bolt Zap
Byte Pxl Glch Lag LAG Ping Kd KD 2Kd Wins W Lz Mvp MVP Clch Grit Hoss Tank Medc Doc Vet VET OG Og og OGs Fam FAM
Crew CRW Gang Mob Cult Pack Hive Nest Den Rex Kng KING Qn Lord Duke Earl Baron Sir Mr Mrs Jr Sr III II IV VII
XIV 99 77 23 007 101 404 911 4U 2Fst Fst Slw Hi Yo Sup Boi Kid Kidz Yeet Bruh Fr FR Tbh Idk Nvm Gl Hf GLHF
Wp Ns Ez EZ L8r Brb Afk AFK #1 No1 Top TOP Pro1 Hard Soft Cold Hot Dry Raw RAW Bad BAD Gud Mad MAD Sad Glad
Rich Poor Kek Lul Pog POG Crzy Wild WLD Feral Pure Dark DRK Lite Grey Gray Iron Stl Gold Slvr Chrm Jade Ruby Opal
Onyx Coal Ash Dust Rust Sand Rock Clay Mud Fog Mist Rain Hail Snow Wind Gale Storm Sun Moon Star Sky Void Abys
Pit Hole Cave Fort Base Camp Rush Push Hold Flnk Peek Pre Nade NADE Frag Molly Stim Knf KNF Tomo Ammo Mag Clip
Scop Sght Dot Holo ACOG Ext Silc Grip Stck Barl Muzz Bolt Semi Auto Pump Slug Buck Flag Bomb Plnt Dfse Cap Zone
-_- ^^ .-. :D :P ;) >.< o_O x_x T_T *_* $ub ~Rx~ .eZ. |Rx| [x] (o) <o> -X- =O= +1 #GG !gg""".split()

BAD = set('^{}@\\";?')


def ok(t):
    if not 1 <= len(t) <= 4:
        return False
    if any(c in BAD or not (32 <= ord(c) < 127) for c in t):
        return False
    if not t.strip() or t[0] == '#':  # a line starting with # is a note for CodXe
        return False
    s = t.replace(' ', '')
    if s in ('IW', '1W', 'lW', 'lw') or s.lower().startswith('iw'):
        return False
    return True


out, seen, refused = [], set(), []
for group in (SOURCE_TEAMS, SOURCE_NAMES, STYLE):
    for t in group:
        if not ok(t):
            refused.append(t)
            continue
        k = t.lower()
        if k in seen:
            continue
        seen.add(k)
        out.append(t)

# Keep every source tag; take the rest from STYLE spread over the whole list (fixed seed), so letters, numbers and
# symbols all stay in.
n_src = len([t for t in out if t in SOURCE_TEAMS or t in SOURCE_NAMES])
style = out[n_src:]
random.seed(20261126)
keep = set(random.sample(range(len(style)), 300 - n_src)) if len(style) > 300 - n_src else set(range(len(style)))
out = out[:n_src] + [t for i, t in enumerate(style) if i in keep]
assert len(out) == 300, len(out)
here = os.path.dirname(os.path.abspath(__file__))
p = os.path.join(here, '..', '..', 'scriptdata', 'clantags.txt')
with open(p, 'w', newline='\r\n') as f:
    # Read by CodXe (bots module) at the first bot of a launch: one tag a line; lines starting with # are notes;
    # "# percent <n>" is how many bots in a hundred get a tag.
    f.write('# Clan tags for Bot Warfare bots, one a line, at most 4 characters. Read by CodXe.\n')
    f.write('# Written by xenonse/tools/make_clantags.py, which lists the sources.\n')
    f.write('# percent 75\n')
    f.write('\n'.join(out) + '\n')
lens = [len(x) for x in out]
print('tags', len(out), 'lengths', {n: lens.count(n) for n in sorted(set(lens))},
      'with digit', sum(any(c.isdigit() for c in x) for x in out),
      'with symbol', sum(any(not c.isalnum() for c in x) for x in out),
      'mixed case', sum(x != x.lower() and x != x.upper() for x in out),
      'refused', refused)
