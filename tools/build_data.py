#!/usr/bin/env python3
"""Build data/spirits.json and data/content.json from the Spirit Arena roster.

The roster text is the Shaman Impact / Spirit Arena source of truth copied in
third_party/spirit-arena/SpiritRoster.kt (sha256 matches the v0.2.79 archive).
Combat effect ops are a real-time adaptation of those written numbers: shop
combat is cooldown action combat, so arena energy dice are not spent.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def dmg(n, **k):
    return {"op": "damage", "amount": n, **k}


def aoe(n):
    return {"op": "damage_aoe", "amount": n}


def dif(status, n):
    return {"op": "damage_if", "status": status, "amount": n}


def apply(status, duration, stacks=1):
    return {"op": "apply", "status": status, "duration": duration, "stacks": stacks}


def stack(status, stacks, mx, at_max, consume=True):
    return {
        "op": "stack",
        "status": status,
        "stacks": stacks,
        "max": mx,
        "at_max": at_max,
        "consume": consume,
    }


def shield(n):
    return {"op": "shield", "amount": n}


def heal(n):
    return {"op": "heal", "amount": n}


def stun(t):
    return {"op": "stun", "duration": t}


def thorns(n, t):
    return {"op": "thorns", "amount": n, "duration": t}


def dot(status, dps, t):
    return {"op": "dot", "status": status, "dps": dps, "duration": t}


def weaken(n, t):
    return {"op": "weaken", "amount": n, "duration": t}


def self_dmg(n):
    return {"op": "self_damage", "amount": n}


def steal(n):
    return {"op": "shield_steal", "amount": n}


def buff(stat, n, t):
    return {"op": "buff", "stat": stat, "amount": n, "duration": t}


def summon(name, hp, damage, t):
    return {"op": "summon", "name": name, "hp": hp, "damage": damage, "duration": t}


def aura(stat, n):
    return {"op": "aura", "stat": stat, "amount": n}


def cleanse(n=1):
    return {"op": "cleanse", "count": n}


STUN_MAX = {"op": "stun", "duration": 1.3}

SPIRITS = [
    {
        "id": "kitsune",
        "name": "Kitsuné",
        "element": "fire",
        "role": "utility",
        "silhouette": "fox",
        "summary": "A fox spirit that uses Foxfire, bewitchment, and hidden retaliation to outwit enemies.",
        "max_health": 100,
        "attack_range": 3.0,
        "passive": {
            "name": "Foxfire",
            "description": "Kitsuné's damaging moves and hostile tricks mark enemies with Foxfire.",
            "hooks": [{"on": "deal_damage", "effects": [apply("foxfire", 8)]}],
        },
        "moves": [
            {
                "id": "kitsunebi",
                "name": "Kitsunebi",
                "cooldown": 1.6,
                "range": 8.0,
                "description": "Deal 25 damage to an enemy. If the target already has Foxfire, deal 10 extra damage.",
                "effects": [dmg(25), dif("foxfire", 10), apply("foxfire", 8)],
            },
            {
                "id": "bewitch",
                "name": "Bewitch",
                "cooldown": 6.0,
                "range": 9.0,
                "description": "Bewitch an enemy for 2 turns. During that time, it cannot harm Kitsuné's allies.",
                "effects": [apply("bewitched", 3.2), stun(3.2)],
            },
            {
                "id": "false_form",
                "name": "False Form",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Gain False Form with no turn limit. Enemies that attack Kitsuné take 20 damage. This effect is Undetectable.",
                "effects": [thorns(20, 10)],
            },
        ],
        "identity_bonus": {"shop_charm": 0.2, "forge_speed": 0.1},
    },
    {
        "id": "white_stag",
        "name": "White Stag",
        "element": "light",
        "role": "support",
        "silhouette": "stag",
        "summary": "An elusive guide that protects allies with lasting shields and rewards them for pursuing its quarry.",
        "max_health": 100,
        "attack_range": 3.2,
        "passive": {
            "name": "Guiding Presence",
            "description": "At the start of White Stag's team's turn, the living ally with the lowest health gains 10 shield. This shield stacks and lasts until damage destroys it.",
            "hooks": [{"on": "interval", "every": 8.0, "effects": [shield(10)]}],
        },
        "moves": [
            {
                "id": "otherworld_protection",
                "name": "Otherworld's Protection",
                "cooldown": 5.0,
                "range": 0.0,
                "description": "Give an ally 30 shield. After the next enemy turn, any remaining shield from this move becomes healing for that ally.",
                "effects": [shield(30), apply("shield_to_heal", 4.0)],
            },
            {
                "id": "follow_stag",
                "name": "Follow the Stag",
                "cooldown": 6.0,
                "range": 10.0,
                "description": "Mark an enemy as Quarry with no turn limit. Allies restore 10 health when they damage the marked enemy.",
                "effects": [apply("quarry", 12), dmg(8)],
            },
            {
                "id": "otherworld_path",
                "name": "Otherworld Path",
                "cooldown": 8.0,
                "range": 0.0,
                "description": "For 2 turns, an ally restores 15 health at the end of its team's turn and takes 10 less damage from incoming hits.",
                "effects": [heal(15), apply("regen", 6, 8), buff("guard", 10, 6)],
            },
        ],
        "identity_bonus": {"shop_charm": 0.15},
    },
    {
        "id": "black_dog",
        "name": "Black Dog",
        "element": "shadow",
        "role": "assassin",
        "silhouette": "hound",
        "summary": "A spectral hunter that marks its prey with Omen and builds toward a stunning attack.",
        "max_health": 100,
        "attack_range": 2.6,
        "passive": {
            "name": "Death Omen",
            "description": "Whenever Black Dog deals damage, the target gains 1 Omen, up to once per target each turn. At 3 Omen, the target is stunned for 1 turn and all Omen stacks are removed.",
            "hooks": [
                {
                    "on": "deal_damage",
                    "effects": [stack("omen", 1, 3, STUN_MAX, True)],
                }
            ],
        },
        "moves": [
            {
                "id": "spectral_bite",
                "name": "Spectral Bite",
                "cooldown": 1.5,
                "range": 2.6,
                "description": "Deal 25 damage to an enemy. If it already has Omen, it takes 15 more damage next turn and gains another Omen.",
                "effects": [dmg(25), dif("omen", 15), stack("omen", 1, 3, STUN_MAX, True)],
            },
            {
                "id": "stalk",
                "name": "Stalk",
                "cooldown": 6.5,
                "range": 8.0,
                "description": "Apply 1 Omen to every enemy.",
                "effects": [stack("omen", 1, 3, STUN_MAX, True), aoe(6)],
            },
            {
                "id": "apparition",
                "name": "Apparition",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Gain an Undetectable Apparition. After Black Dog is attacked, gain 1 Shadow energy on each turn that it takes damage for the next 2 turns.",
                "effects": [buff("damage", 8, 6), thorns(8, 6)],
            },
        ],
        "identity_bonus": {"combat_damage": 0.15},
    },
    {
        "id": "thunderbird",
        "name": "Thunderbird",
        "element": "light",
        "role": "damage",
        "silhouette": "bird",
        "summary": "A storm spirit that builds power and punishes enemies for breaking its shield.",
        "max_health": 100,
        "attack_range": 9.0,
        "passive": {
            "name": "Gathering Storm",
            "description": "Using a move builds Storm. At 3 Storm, Thunderbird's next damaging move deals 15 extra damage.",
            "hooks": [{"on": "cast", "effects": [stack("storm", 1, 3, {"op": "buff", "stat": "damage", "amount": 15, "duration": 4}, True)]}],
        },
        "moves": [
            {
                "id": "lightning_strike",
                "name": "Lightning Strike",
                "cooldown": 1.5,
                "range": 11.0,
                "description": "Deal 25 damage to an enemy.",
                "effects": [dmg(25)],
            },
            {
                "id": "rolling_thunder",
                "name": "Rolling Thunder",
                "cooldown": 6.0,
                "range": 10.0,
                "description": "Deal 15 damage to every enemy and apply Shocked to each of them. Shocked reduces the damage of their next harmful move by 10.",
                "effects": [aoe(15), weaken(10, 5)],
            },
            {
                "id": "storm_wings",
                "name": "Storm Wings",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Give Thunderbird 20 shield. If an enemy breaks this shield, Thunderbird gains maximum Storm and that enemy becomes Shocked.",
                "effects": [shield(20), apply("storm_guard", 6)],
            },
        ],
        "identity_bonus": {"research_speed": 0.25, "haul_speed": 0.15},
    },
    {
        "id": "selkie",
        "name": "Selkie",
        "element": "water",
        "role": "support",
        "silhouette": "seal",
        "summary": "A seal shapeshifter that protects allies with healing and lends them its resilient skin.",
        "max_health": 100,
        "attack_range": 2.8,
        "passive": {
            "name": "Seal Skin",
            "description": "Seal Skin reduces damage taken by 5. Once Selkie reaches 50 health or less, it gains 30 shield and upgrades to Steel Skin, which reduces damage by 10, unless it has lent the skin to an ally.",
            "hooks": [{"on": "start", "effects": [buff("guard", 5, 999)]}, {"on": "low_health", "threshold": 50, "effects": [shield(30), buff("guard", 10, 999)]}],
        },
        "moves": [
            {
                "id": "tidal_recovery",
                "name": "Tidal Recovery",
                "cooldown": 5.0,
                "range": 0.0,
                "description": "For 3 turns, an ally restores 10 health at the end of its team's turn. If Selkie targets itself, it restores 15 health each turn instead.",
                "effects": [apply("regen", 7, 8), heal(10)],
            },
            {
                "id": "return_sea",
                "name": "Return to the Sea",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Restore 20 health to every ally. Any healing Selkie receives above its maximum health becomes shield for Selkie.",
                "effects": [heal(20), apply("overheal_shield", 6)],
            },
            {
                "id": "shed_skin",
                "name": "Shed the Skin",
                "cooldown": 8.0,
                "range": 0.0,
                "description": "Give an ally Steel Skin, which reduces incoming damage by 10 while Selkie is alive. While the skin is lent out, Selkie keeps only Seal Skin, which reduces damage by 5.",
                "effects": [buff("guard", 10, 8), shield(10)],
            },
        ],
        "identity_bonus": {"herb_speed": 0.15},
    },
    {
        "id": "basilisk",
        "name": "Basilisk",
        "element": "earth",
        "role": "control",
        "silhouette": "serpent",
        "summary": "A venomous king-serpent that gradually petrifies enemies who attack it.",
        "max_health": 100,
        "attack_range": 3.0,
        "passive": {
            "name": "Petrifying Presence",
            "description": "Enemies that harm Basilisk gain 1 Petrification. At 3 stacks, the enemy is stunned for 1 turn and all Petrification stacks are removed.",
            "hooks": [{"on": "take_damage", "effects": [stack("petrify", 1, 3, STUN_MAX, True)]}],
        },
        "moves": [
            {
                "id": "venomous_fang",
                "name": "Venomous Fang",
                "cooldown": 1.6,
                "range": 3.0,
                "description": "Deal 20 damage to an enemy and apply Venom for 2 turns. Venom deals 10 damage at the end of the target's team's turn.",
                "effects": [dmg(20), dot("venom", 8, 4)],
            },
            {
                "id": "stone_gaze",
                "name": "Stone Gaze",
                "cooldown": 6.0,
                "range": 9.0,
                "description": "Apply 2 Petrification stacks to an enemy. At 3 stacks, Petrification stuns the target for 1 turn and removes all of its stacks.",
                "effects": [stack("petrify", 2, 3, STUN_MAX, True)],
            },
            {
                "id": "serpent_king",
                "name": "Serpent King",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Give Basilisk 25 shield. While the shield remains, enemies that attack Basilisk take 10 damage.",
                "effects": [shield(25), thorns(10, 6)],
            },
        ],
        "identity_bonus": {"mine_speed": 0.15},
    },
    {
        "id": "phoenix",
        "name": "Phoenix",
        "element": "fire",
        "role": "damage",
        "silhouette": "phoenix",
        "summary": "A reborn flame spirit that sacrifices its own health to overwhelm enemies.",
        "max_health": 80,
        "attack_range": 3.4,
        "passive": {
            "name": "Rebirth",
            "description": "The first time Phoenix would be defeated, it becomes Ashes for 1 turn. It then returns with 40 health.",
            "hooks": [{"on": "would_die", "effects": [{"op": "revive", "health": 40, "delay": 1.2}]}],
        },
        "moves": [
            {
                "id": "scorching_wing",
                "name": "Scorching Wing",
                "cooldown": 1.6,
                "range": 3.6,
                "description": "Deal 25 damage to an enemy and apply Burn for 2 turns. Burn deals 10 damage at the end of the target's team's turn.",
                "effects": [dmg(25), dot("burn", 8, 4)],
            },
            {
                "id": "immolation",
                "name": "Immolation",
                "cooldown": 6.5,
                "range": 3.6,
                "description": "Phoenix loses 20 health, then deals 40 damage to an enemy. If Phoenix has 40 health or less after this health loss, deal 50 damage instead.",
                "effects": [self_dmg(20), dmg(40), {"op": "damage_if_self_below", "health": 40, "amount": 10}],
            },
            {
                "id": "from_ashes",
                "name": "From the Ashes",
                "cooldown": 8.0,
                "range": 0.0,
                "description": "Restore 25 health to Phoenix. After Phoenix has used Rebirth, restore 35 health and give it 15 shield instead.",
                "effects": [heal(25), {"op": "heal_if_revived", "amount": 10}, {"op": "shield_if_revived", "amount": 15}],
            },
        ],
        "identity_bonus": {"forge_speed": 0.15, "craft_quality": 0.1},
    },
    {
        "id": "owl",
        "name": "Owl Spirit",
        "element": "shadow",
        "role": "utility",
        "silhouette": "owl",
        "summary": "A watchful spirit that reveals enemy information and sets hidden traps.",
        "max_health": 100,
        "attack_range": 8.0,
        "passive": {
            "name": "Foresight",
            "description": "Foresight reveals the enemy team's energy, available moves, cooldowns, and Undetectable effects.",
            "hooks": [{"on": "start", "effects": [{"op": "reveal"}]}],
        },
        "moves": [
            {
                "id": "omen_sight",
                "name": "Omen Sight",
                "cooldown": 4.5,
                "range": 11.0,
                "description": "Mark an enemy with Omen Sight for 2 turns. If it repeats the move it used previously, it takes 20 damage.",
                "effects": [apply("omen_sight", 5), dmg(8)],
            },
            {
                "id": "silence_night",
                "name": "Silence of Night",
                "cooldown": 7.0,
                "range": 11.0,
                "description": "Put one enemy move on a 2-turn cooldown. If that move is already on cooldown, increase its remaining cooldown by 1 turn instead.",
                "effects": [{"op": "silence", "duration": 3.5}],
            },
            {
                "id": "watching_eyes",
                "name": "Watching Eyes",
                "cooldown": 3.5,
                "range": 11.0,
                "description": "Place an Undetectable trap on an enemy. The next time it uses a harmful move, it takes 20 damage. Multiple Watching Eyes traps can stack.",
                "effects": [apply("watch_trap", 8), stack("watch_trap", 1, 4, {"op": "damage", "amount": 0}, False)],
            },
        ],
        "identity_bonus": {"research_speed": 0.45},
    },
    {
        "id": "kappa",
        "name": "Kappa",
        "element": "water",
        "role": "utility",
        "silhouette": "kappa",
        "summary": "A river trickster that stores Water Reserve and manipulates both teams' energy.",
        "max_health": 100,
        "attack_range": 2.8,
        "passive": {
            "name": "Head Dish",
            "description": "Kappa starts with 3 Water Reserve and gains 1 at the start of each of its team's turns, up to a maximum of 3.",
            "hooks": [{"on": "start", "effects": [stack("reserve", 3, 3, {"op": "shield", "amount": 0}, False)]}, {"on": "interval", "every": 7.0, "effects": [stack("reserve", 1, 3, {"op": "shield", "amount": 0}, False)]}],
        },
        "moves": [
            {
                "id": "river_drag",
                "name": "River Drag",
                "cooldown": 1.6,
                "range": 3.0,
                "description": "Deal 20 damage to an enemy. Spend Water Reserve to reduce the damage of the target's next attack by 10.",
                "effects": [dmg(20), weaken(10, 4)],
            },
            {
                "id": "spill_dish",
                "name": "Spill the Dish",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Consume all of Kappa's Water Reserve. Kappa gains 20 shield for each reserve consumed.",
                "effects": [{"op": "shield_per_stack", "status": "reserve", "amount": 20, "consume": True}],
            },
            {
                "id": "cucumber_bargain",
                "name": "Cucumber Bargain",
                "cooldown": 6.5,
                "range": 8.0,
                "description": "Place a trap on an enemy. The next time it uses a harmful move, steal 1 random energy from its team.",
                "effects": [apply("bargain", 7), weaken(8, 7)],
            },
        ],
        "identity_bonus": {"alchemy_speed": 0.15, "herb_speed": 0.1},
    },
    {
        "id": "yuki_onna",
        "name": "Yuki-onna",
        "element": "water",
        "role": "control",
        "silhouette": "maiden",
        "summary": "A snow spirit that builds Chill on enemies and follows it with delayed damage.",
        "max_health": 100,
        "attack_range": 8.0,
        "passive": {
            "name": "Bitter Cold",
            "description": "When an enemy reaches 3 Chill, it takes 15 damage immediately and 10 more damage next turn. All Chill stacks are then removed.",
            "hooks": [],
        },
        "moves": [
            {
                "id": "freezing_breath",
                "name": "Freezing Breath",
                "cooldown": 1.8,
                "range": 8.5,
                "description": "Apply 1 Chill to an enemy. At the end of its next turn, it takes 30 damage and gains 1 more Chill.",
                "effects": [stack("chill", 1, 3, {"op": "damage", "amount": 15}, True), dot("chill_burst", 10, 2.2)],
            },
            {
                "id": "snowbound",
                "name": "Snowbound",
                "cooldown": 6.0,
                "range": 8.0,
                "description": "Deal 15 damage to every enemy and apply 1 Chill to each of them.",
                "effects": [aoe(15), stack("chill", 1, 3, {"op": "damage", "amount": 15}, True)],
            },
            {
                "id": "broken_promise",
                "name": "Broken Promise",
                "cooldown": 7.0,
                "range": 9.0,
                "description": "Place an Undetectable trap on an enemy move. When that move is used, its user takes 25 damage and gains Chill.",
                "effects": [apply("promise", 7), stack("chill", 1, 3, {"op": "damage", "amount": 15}, True)],
            },
        ],
        "identity_bonus": {"alchemy_speed": 0.2},
    },
    {
        "id": "oni",
        "name": "Oni",
        "element": "earth",
        "role": "bruiser",
        "silhouette": "oni",
        "summary": "A horned warrior that builds Rage when attacked and unleashes it in a powerful strike.",
        "max_health": 120,
        "attack_range": 2.8,
        "passive": {
            "name": "Rage",
            "description": "Each enemy hit Oni takes grants 1 Rage, with no stack limit. Each stack adds 5 damage to Oni's next damaging move, which consumes all Rage.",
            "hooks": [{"on": "take_damage", "effects": [stack("rage", 1, 12, {"op": "buff", "stat": "flat_next", "amount": 0, "duration": 0}, False)]}],
        },
        "moves": [
            {
                "id": "kanabo_smash",
                "name": "Kanabō Smash",
                "cooldown": 1.5,
                "range": 2.8,
                "description": "Deal 25 damage to an enemy, plus Oni's Rage bonus. Deal 15 extra damage against a shield.",
                "effects": [dmg(25), {"op": "damage_per_stack", "status": "rage", "amount": 5, "consume": True}, {"op": "damage_if_shield", "amount": 15}],
            },
            {
                "id": "demon_endurance",
                "name": "Demon's Endurance",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Give Oni 30 shield. While Demon's Endurance is active, Oni gains extra Rage when it takes damage.",
                "effects": [shield(30), apply("endurance", 7)],
            },
            {
                "id": "crushing_blow",
                "name": "Crushing Blow",
                "cooldown": 6.5,
                "range": 2.9,
                "description": "Deal 35 damage to an enemy, plus 5 for each Rage stack. If Oni has at least 3 Rage, also stun the target for 1 turn. Consume all Rage after the attack.",
                "effects": [dmg(35), {"op": "damage_per_stack", "status": "rage", "amount": 5, "consume": True}, {"op": "stun_if_stack", "status": "rage", "need": 3, "duration": 1.2}],
            },
        ],
        "identity_bonus": {"mine_speed": 0.15, "carry_bonus": 2},
    },
    {
        "id": "jorogumo",
        "name": "Jorōgumo",
        "element": "shadow",
        "role": "strategist",
        "silhouette": "spider",
        "summary": "A spider strategist that predicts enemy moves, sets hidden traps, and drains a chosen victim.",
        "max_health": 100,
        "attack_range": 7.0,
        "passive": {
            "name": "Choose Your Struggle",
            "description": "Each turn, secretly choose one enemy move. If that move is used during the turn, its user takes 15 damage.",
            "hooks": [{"on": "enemy_attack", "effects": [dmg(8)]}],
        },
        "moves": [
            {
                "id": "spiders_kiss",
                "name": "Spider's Kiss",
                "cooldown": 5.5,
                "range": 7.5,
                "description": "Drain 15 health from a chosen enemy each turn. Jorōgumo can drain only one victim at a time.",
                "effects": [dot("drain", 8, 5), heal(8)],
            },
            {
                "id": "silken_gambit",
                "name": "Silken Gambit",
                "cooldown": 5.0,
                "range": 8.0,
                "description": "Place an Undetectable trap on an enemy. If it uses a harmful move against anyone other than Jorōgumo, it takes 20 damage.",
                "effects": [apply("gambit", 6)],
            },
            {
                "id": "web_choices",
                "name": "Web of Choices",
                "cooldown": 6.5,
                "range": 8.0,
                "description": "Mark an enemy for 2 turns. If it harms one of Jorōgumo's allies, it takes damage. If it targets Jorōgumo, she gains a shield instead.",
                "effects": [apply("web", 5), thorns(12, 5)],
            },
        ],
        "identity_bonus": {"craft_quality": 0.2},
    },
    {
        "id": "tengu",
        "name": "Tengu",
        "element": "light",
        "role": "duelist",
        "silhouette": "tengu",
        "summary": "A mountain duelist whose successful counters build lasting power through Pride.",
        "max_health": 100,
        "attack_range": 3.2,
        "passive": {
            "name": "Pride",
            "description": "Successful counters grant Pride. Each stack permanently adds 10 damage to Tengu's damaging moves and is never consumed.",
            "hooks": [],
        },
        "moves": [
            {
                "id": "feather_fan",
                "name": "Feather Fan",
                "cooldown": 1.5,
                "range": 3.4,
                "description": "Deal 20 damage to an enemy, plus Tengu's Pride bonus. If the target used a harmful move last turn, deal 10 extra damage and gain Pride.",
                "effects": [dmg(20), {"op": "damage_per_stack", "status": "pride", "amount": 6, "consume": False}, {"op": "pride_on_counter", "amount": 10}],
            },
            {
                "id": "mountain_discipline",
                "name": "Mountain Discipline",
                "cooldown": 4.5,
                "range": 0.0,
                "description": "Negate the first harmful move that targets Tengu this turn. If Tengu counters a move this way, it gains Pride.",
                "effects": [apply("counter", 2.5), stack("pride", 0, 8, {"op": "buff", "stat": "damage", "amount": 0, "duration": 0}, False)],
            },
            {
                "id": "heavenly_technique",
                "name": "Heavenly Technique",
                "cooldown": 6.5,
                "range": 3.6,
                "description": "Deal 30 damage to an enemy, plus Tengu's Pride bonus. If Tengu has at least 3 Pride, also stun the target for 1 turn.",
                "effects": [dmg(30), {"op": "damage_per_stack", "status": "pride", "amount": 6, "consume": False}, {"op": "stun_if_stack", "status": "pride", "need": 3, "duration": 1.2}],
            },
        ],
        "identity_bonus": {"haul_speed": 0.35},
    },
    {
        "id": "nekomata",
        "name": "Nekomata",
        "element": "shadow",
        "role": "utility",
        "silhouette": "cat",
        "summary": "A vengeful two-tailed cat that turns grudges and fallen spirits against its enemies.",
        "max_health": 100,
        "attack_range": 2.7,
        "passive": {
            "name": "Grudge",
            "description": "Enemies that damage Nekomata's team gain Grudge, up to once per enemy each turn.",
            "hooks": [{"on": "take_damage", "effects": [stack("grudge", 1, 8, {"op": "damage", "amount": 0}, False)]}],
        },
        "moves": [
            {
                "id": "vengeful_claw",
                "name": "Vengeful Claw",
                "cooldown": 1.4,
                "range": 2.7,
                "description": "Deal 20 damage to an enemy, plus 5 for each Grudge stack on that enemy.",
                "effects": [dmg(20), {"op": "damage_per_stack", "status": "grudge", "amount": 5, "consume": False}],
            },
            {
                "id": "corpse_dance",
                "name": "Corpse Dance",
                "cooldown": 8.0,
                "range": 3.0,
                "description": "Choose and copy an active move from a fallen spirit. Copied beneficial moves target Nekomata; copied enemy moves use your selected enemy. Corpse Dance itself cannot be copied. If no fallen spirit is available, apply Grudge to two random enemies instead.",
                "effects": [{"op": "copy_fallen"}, aoe(8), stack("grudge", 1, 8, {"op": "damage", "amount": 0}, False)],
            },
            {
                "id": "nine_lives",
                "name": "Nine Lives' Revenge",
                "cooldown": 5.5,
                "range": 8.0,
                "description": "Place an Undetectable retaliation curse on an enemy. The next time the cursed enemy uses a harmful move, it takes 20 damage and gains Grudge.",
                "effects": [apply("nine_lives", 7), stack("grudge", 1, 8, {"op": "damage", "amount": 0}, False)],
            },
        ],
        "identity_bonus": {"combat_damage": 0.1, "shop_charm": 0.05},
    },
    {
        "id": "rokurokubi",
        "name": "Rokurokubi",
        "element": "shadow",
        "role": "assassin",
        "silhouette": "neck",
        "summary": "A hidden night predator that uses its impossible reach to punish defensive moves.",
        "max_health": 100,
        "attack_range": 4.5,
        "passive": {
            "name": "Night Form",
            "description": "Using Rokurokubi's first Undetectable move permanently activates Night Form, which adds 10 damage to its attacks.",
            "hooks": [],
        },
        "moves": [
            {
                "id": "long_neck",
                "name": "Long-Neck Strike",
                "cooldown": 1.5,
                "range": 5.5,
                "description": "Deal 25 damage to an enemy. If the target used a non-harmful move last turn, this attack bypasses its shield.",
                "effects": [dmg(25), {"op": "pierce_if_idle", "amount": 10}],
            },
            {
                "id": "wandering_head",
                "name": "Wandering Head",
                "cooldown": 5.0,
                "range": 8.0,
                "description": "Place an Undetectable delayed attack on an enemy. It takes 20 damage when the attack resolves, or 30 damage if it uses a harmful move first.",
                "effects": [apply("night_form_flag", 999), dot("wander", 10, 2.4), buff("damage", 10, 999)],
            },
            {
                "id": "hidden_hunger",
                "name": "Hidden Hunger",
                "cooldown": 6.5,
                "range": 8.0,
                "description": "Curse an enemy for 2 turns. Whenever it uses a non-harmful move, it takes 15 damage, or 25 damage while Rokurokubi is in Night Form.",
                "effects": [apply("hunger", 5), dmg(10)],
            },
        ],
        "identity_bonus": {"combat_damage": 0.12},
    },
    {
        "id": "kamaitachi",
        "name": "Kamaitachi",
        "element": "fire",
        "role": "assassin",
        "silhouette": "weasel",
        "summary": "A swift wind-weasel that leaves lasting Cuts and strikes before enemies can react.",
        "max_health": 100,
        "attack_range": 3.2,
        "passive": {
            "name": "Razor Wind",
            "description": "The first time Kamaitachi damages each enemy during a turn, that enemy gains 1 Cut. Each Cut adds 5 damage to Kamaitachi's attacks against that enemy.",
            "hooks": [{"on": "deal_damage", "effects": [stack("cut", 1, 6, {"op": "damage", "amount": 0}, False)]}],
        },
        "moves": [
            {
                "id": "sickle_wind",
                "name": "Sickle Wind",
                "cooldown": 1.3,
                "range": 3.4,
                "description": "Deal 20 damage to an enemy, plus 5 for each Cut on that enemy.",
                "effects": [dmg(20), {"op": "damage_per_stack", "status": "cut", "amount": 5, "consume": False}],
            },
            {
                "id": "passing_slash",
                "name": "Passing Slash",
                "cooldown": 4.8,
                "range": 6.0,
                "description": "Place an Undetectable delayed attack on an enemy. It takes 25 damage when the attack resolves, or 35 damage if it uses a harmful move first.",
                "effects": [dot("slash", 12, 2.2), dmg(10)],
            },
            {
                "id": "whirlwind_hunt",
                "name": "Whirlwind Hunt",
                "cooldown": 6.2,
                "range": 6.0,
                "description": "Deal 15 damage to every enemy. Enemies with at least 2 Cuts take 25 damage instead.",
                "effects": [aoe(15), {"op": "aoe_if_stack", "status": "cut", "need": 2, "amount": 10}],
            },
        ],
        "identity_bonus": {"haul_speed": 0.45},
    },
    {
        "id": "nurikabe",
        "name": "Nurikabe",
        "element": "earth",
        "role": "tank",
        "silhouette": "wall",
        "summary": "A living wall that shields allies, redirects attacks, and prevents enemies from focusing on one target.",
        "max_health": 140,
        "attack_range": 2.4,
        "passive": {
            "name": "Living Wall",
            "description": "Whenever an ally takes damage, Nurikabe gains 5 shield. This shield stacks and lasts until damage destroys it.",
            "hooks": [{"on": "take_damage", "effects": [shield(5)]}],
        },
        "moves": [
            {
                "id": "block_path",
                "name": "Block the Path",
                "cooldown": 5.0,
                "range": 0.0,
                "description": "Protect an ally for 1 turn. Harmful single-target moves cannot affect that ally while this protection is active.",
                "effects": [buff("guard", 18, 2.4), shield(15)],
            },
            {
                "id": "endless_wall",
                "name": "Endless Wall",
                "cooldown": 7.5,
                "range": 0.0,
                "description": "For 2 turns, redirect harmful single-target moves aimed at Nurikabe's allies to Nurikabe instead.",
                "effects": [shield(25), thorns(6, 5)],
            },
            {
                "id": "no_way",
                "name": "No Way Around",
                "cooldown": 6.5,
                "range": 7.0,
                "description": "Restrict an enemy for 2 turns. It cannot target the same spirit with harmful moves twice in a row.",
                "effects": [weaken(12, 4.5), apply("restrict", 4.5)],
            },
        ],
        "identity_bonus": {"carry_bonus": 4},
    },
    {
        "id": "karakasa",
        "name": "Karakasa-obake",
        "element": "light",
        "role": "utility",
        "silhouette": "umbrella",
        "summary": "A living umbrella that startles attackers and redirects danger away from its allies.",
        "max_health": 90,
        "attack_range": 2.8,
        "passive": {
            "name": "Startle",
            "description": "Whenever an enemy targets Karakasa with a harmful move, that enemy's next harmful move deals 10 less damage. This effect can trigger repeatedly.",
            "hooks": [{"on": "take_damage", "effects": [weaken(10, 3.5)]}],
        },
        "moves": [
            {
                "id": "umbrella_guard",
                "name": "Umbrella Guard",
                "cooldown": 5.0,
                "range": 0.0,
                "description": "Give an ally 25 shield. If this shield breaks, Karakasa gains 15 shield.",
                "effects": [shield(25), apply("umbrella", 6)],
            },
            {
                "id": "hop_away",
                "name": "Hop Away",
                "cooldown": 4.5,
                "range": 0.0,
                "description": "Protect an ally from the next harmful single-target move. Redirect that move to Karakasa and reduce its damage by 10.",
                "effects": [buff("guard", 14, 2.2), apply("redirect", 2.2)],
            },
            {
                "id": "long_tongue",
                "name": "Long Tongue",
                "cooldown": 5.5,
                "range": 6.5,
                "description": "Deal 20 damage to an enemy, then steal up to 15 of its remaining shield. If the target has no shield, apply Startled instead.",
                "effects": [dmg(20), steal(15), weaken(8, 3)],
            },
        ],
        "identity_bonus": {"shop_charm": 0.2, "shop_speed": 0.1},
    },
    {
        "id": "gashadokuro",
        "name": "Gashadokuro",
        "element": "shadow",
        "role": "finisher",
        "silhouette": "giant",
        "summary": "A colossal skeleton that weakens enemy healing and grows stronger by consuming fallen spirits.",
        "max_health": 130,
        "attack_range": 3.4,
        "passive": {
            "name": "Miasma of the Dead",
            "description": "While Gashadokuro is alive, each instance of healing received by an enemy is reduced by 15.",
            "hooks": [{"on": "start", "effects": [aura("heal_reduction", 15)]}],
        },
        "moves": [
            {
                "id": "skeletal_crush",
                "name": "Skeletal Crush",
                "cooldown": 1.7,
                "range": 3.4,
                "description": "Deal 25 damage to an enemy. Its team gains 1 less energy on its next turn.",
                "effects": [dmg(25), weaken(8, 3)],
            },
            {
                "id": "grave_armor",
                "name": "Grave Armor",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Give Gashadokuro 30 shield, plus 20 for each fallen ally.",
                "effects": [shield(30), {"op": "shield_if_revived", "amount": 10}],
            },
            {
                "id": "devour_fallen",
                "name": "Devour the Fallen",
                "cooldown": 9.0,
                "range": 3.5,
                "description": "Consume a fallen spirit to restore 20 health to Gashadokuro, give it 20 shield, and permanently increase its damage by 15.",
                "effects": [heal(20), shield(20), buff("damage", 8, 999), dmg(15)],
            },
        ],
        "identity_bonus": {"carry_bonus": 5},
    },
    {
        "id": "akaname",
        "name": "Akaname",
        "element": "water",
        "role": "utility",
        "silhouette": "slime",
        "summary": "A grime yōkai that contaminates enemies and exploits their negative effects.",
        "max_health": 100,
        "attack_range": 2.8,
        "passive": {
            "name": "Contaminated",
            "description": "Negative effects applied by Akaname also permanently apply Contaminated. Contaminated reduces healing and shielding received by 10 and counts as 2 negative effects.",
            "hooks": [{"on": "apply_status", "effects": [apply("contaminated", 999)]}],
        },
        "moves": [
            {
                "id": "filthy_tongue",
                "name": "Filthy Tongue",
                "cooldown": 1.5,
                "range": 2.8,
                "description": "Deal 20 damage to an enemy, plus 5 for each negative status effect on it. Contaminated counts as 2 negative effects.",
                "effects": [dmg(20), {"op": "damage_per_negative", "amount": 5}],
            },
            {
                "id": "grime_spread",
                "name": "Grime Spread",
                "cooldown": 6.0,
                "range": 8.0,
                "description": "Copy one negative status effect from the target enemy to another random enemy.",
                "effects": [{"op": "spread_negative"}, dmg(8)],
            },
            {
                "id": "dirty_bath",
                "name": "Dirty Bath",
                "cooldown": 7.0,
                "range": 8.0,
                "description": "Apply Contaminated to every enemy. Whenever an affected enemy receives healing, Akaname restores 5 health.",
                "effects": [apply("contaminated", 999), aoe(6), aura("heal_reduction", 10)],
            },
        ],
        "identity_bonus": {"alchemy_speed": 0.15},
    },
    {
        "id": "ittan_momen",
        "name": "Ittan-momen",
        "element": "light",
        "role": "protection",
        "silhouette": "cloth",
        "summary": "A flying strip of living cloth that binds enemies and wraps allies in protection.",
        "max_health": 90,
        "attack_range": 3.0,
        "passive": {
            "name": "Living Cloth",
            "description": "When Ittan-momen gives an ally a shield, that ally also takes 10 less damage from the next harmful single-target hit.",
            "hooks": [{"on": "shield", "effects": [buff("guard", 10, 4)]}],
        },
        "moves": [
            {
                "id": "smother",
                "name": "Smother",
                "cooldown": 1.6,
                "range": 3.2,
                "description": "Deal 20 damage to an enemy. Its next harmful move deals 10 less damage.",
                "effects": [dmg(20), weaken(10, 4)],
            },
            {
                "id": "protective_wrap",
                "name": "Protective Wrap",
                "cooldown": 5.0,
                "range": 0.0,
                "description": "Give an ally 25 shield and Wrapped. Wrapped reduces the damage of the next harmful single-target hit by 10.",
                "effects": [shield(25), buff("guard", 10, 4)],
            },
            {
                "id": "bind_carry",
                "name": "Bind and Carry",
                "cooldown": 6.5,
                "range": 7.0,
                "description": "Bind an enemy for 1 turn. While bound, it cannot use harmful moves or receive beneficial single-target moves. When the effect ends, it takes 15 damage.",
                "effects": [stun(1.6), dot("bind", 8, 1.8)],
            },
        ],
        "identity_bonus": {"haul_speed": 0.4},
    },
    {
        "id": "tsuchigumo",
        "name": "Tsuchigumo",
        "element": "earth",
        "role": "bruiser",
        "silhouette": "spider",
        "summary": "A giant spider that builds Brood and fills the battlefield with attacking Spiderlings.",
        "max_health": 120,
        "attack_range": 3.2,
        "passive": {
            "name": "Brood Nest",
            "description": "Each time Tsuchigumo deals damage, it gains 1 Brood. At 3 Brood, it spawns a Spiderling with 20 health. Up to 3 Spiderlings can be active at once. Each attacks a random enemy for 10 damage at the end of your turn. Enemies can target them; they grant no dice and do not keep a defeated team in battle.",
            "hooks": [{"on": "deal_damage", "effects": [stack("brood", 1, 3, summon("Spiderling", 20, 10, 12), True)]}],
        },
        "moves": [
            {
                "id": "burrowing_strike",
                "name": "Burrowing Strike",
                "cooldown": 1.6,
                "range": 3.2,
                "description": "Deal 25 damage to an enemy. If Tsuchigumo took no damage last turn, deal 35 damage instead.",
                "effects": [dmg(25), {"op": "damage_if_unhurt", "amount": 10}],
            },
            {
                "id": "webbed_ground",
                "name": "Webbed Ground",
                "cooldown": 6.5,
                "range": 7.0,
                "description": "Cover the enemy team in Webbed Ground for 2 turns. Whenever an enemy uses a harmful move, it takes 10 damage, plus 5 if a Spiderling is active.",
                "effects": [aoe(10), apply("webbed", 5), dot("webbed", 4, 4)],
            },
            {
                "id": "brood_burst",
                "name": "Brood Burst",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Spawn a Spiderling. If 3 Spiderlings are already active, each one attacks a random living enemy for 10 damage instead.",
                "effects": [summon("Spiderling", 20, 10, 12), aoe(6)],
            },
        ],
        "identity_bonus": {"mine_speed": 0.1, "carry_bonus": 1},
    },
    {
        "id": "hoo",
        "name": "Hō-ō",
        "element": "fire",
        "role": "scaling",
        "silhouette": "phoenix",
        "summary": "An auspicious Fire bird that builds Harmony by cleansing, healing, and protecting allies.",
        "max_health": 100,
        "attack_range": 7.5,
        "passive": {
            "name": "Auspicious Presence",
            "description": "When Hō-ō heals or shields an ally, that ally gains Harmony. Each stack adds 5 to the healing and shielding that ally receives from Hō-ō.",
            "hooks": [{"on": "heal", "effects": [stack("harmony", 1, 6, {"op": "heal", "amount": 0}, False)]}, {"on": "shield", "effects": [stack("harmony", 1, 6, {"op": "heal", "amount": 0}, False)]}],
        },
        "moves": [
            {
                "id": "purifying_flame",
                "name": "Purifying Flame",
                "cooldown": 4.5,
                "range": 0.0,
                "description": "Restore 20 health to an ally and remove 1 negative effect. If the ally has no negative effect to remove, also give it 20 shield.",
                "effects": [heal(20), cleanse(1), shield(10)],
            },
            {
                "id": "vermilion_blessing",
                "name": "Vermilion Blessing",
                "cooldown": 7.0,
                "range": 0.0,
                "description": "Give every ally 15 shield. Allies with at least 2 Harmony also restore 15 health.",
                "effects": [shield(15), {"op": "heal_if_stack", "status": "harmony", "need": 2, "amount": 15}],
            },
            {
                "id": "age_peace",
                "name": "Age of Peace",
                "cooldown": 9.0,
                "range": 0.0,
                "description": "For 2 turns, every ally restores 10 health at the end of its team's turn and deals 5 extra damage.",
                "effects": [apply("regen", 6, 6), buff("damage", 5, 6)],
            },
        ],
        "identity_bonus": {"craft_quality": 0.2, "shop_charm": 0.1},
    },
    {
        "id": "umibozu",
        "name": "Umibōzu",
        "element": "water",
        "role": "tank",
        "silhouette": "blob",
        "summary": "A sea apparition that builds Tide under pressure and turns it into powerful shields.",
        "max_health": 140,
        "attack_range": 3.2,
        "passive": {
            "name": "Rising Tide",
            "description": "Whenever Umibōzu takes damage, it gains 1 Tide. Each stack adds 5 to future shields it gains. Tide is not consumed.",
            "hooks": [{"on": "take_damage", "effects": [stack("tide", 1, 10, {"op": "shield", "amount": 0}, False)]}],
        },
        "moves": [
            {
                "id": "capsize",
                "name": "Capsize",
                "cooldown": 1.6,
                "range": 3.3,
                "description": "Deal 25 damage to an enemy. If the target has a shield when the attack begins, deal 10 extra damage.",
                "effects": [dmg(25), {"op": "damage_if_shield", "amount": 10}],
            },
            {
                "id": "black_sea",
                "name": "Black Sea",
                "cooldown": 6.5,
                "range": 7.0,
                "description": "Surround the enemy team with Black Sea for 2 turns. Whenever an enemy uses a harmful move, it takes 10 damage, or 15 damage if it targets Umibōzu.",
                "effects": [aoe(12), dot("black_sea", 5, 4), thorns(8, 4)],
            },
            {
                "id": "drowning_depths",
                "name": "Drowning Depths",
                "cooldown": 8.0,
                "range": 6.0,
                "description": "Give Umibōzu 30 shield, plus 5 for each Tide stack, and deal 15 damage to every enemy. While Umibōzu has at least 30 shield, incoming damage is reduced by 10.",
                "effects": [shield(30), {"op": "shield_per_stack", "status": "tide", "amount": 5, "consume": False}, aoe(15), buff("guard", 10, 5)],
            },
        ],
        "identity_bonus": {"carry_bonus": 2, "alchemy_speed": 0.1},
    },
]

ELEMENT_BONUS = {
    "fire": {"forge_speed": 0.35, "craft_quality": 0.2},
    "water": {"alchemy_speed": 0.35, "herb_speed": 0.25},
    "earth": {"mine_speed": 0.35, "carry_bonus": 3},
    "light": {"shop_speed": 0.3, "shop_charm": 0.12},
    "shadow": {"refund_chance": 0.18, "harvest_speed": 0.12},
}

JOBS = [
    "harvest",
    "mine",
    "haul",
    "craft",
    "research",
    "shopkeep",
    "restock",
    "assist",
    "follow",
    "explore",
    "roam",
]


# What a spirit is good for in the shop, in the words the player sees when
# choosing one. The summary above is about fighting and shows in the profile.
SHOP_LINES = {
    "kitsune": "A clever fox. Customers like this one.",
    "white_stag": "A calm stag. Takes payment fast and charms customers.",
    "black_dog": "A loyal dog. Good at digging up roots and chopping wood.",
    "thunderbird": "A storm bird. Fast at the counter and at research.",
    "selkie": "A gentle seal. Good at picking plants and cooking.",
    "basilisk": "A giant snake. Great at mining iron and stone.",
    "phoenix": "A bird of fire. A good cook that can also chop wood.",
    "owl": "A wise owl. The best at research.",
    "kappa": "A river spirit. Good at cooking and farming.",
    "yuki_onna": "A snow spirit. Good at cooking and picking plants.",
    "oni": "A big, strong ogre. Great at mining, and carries a lot.",
    "jorogumo": "A spider spirit. Very good at picking plants.",
    "tengu": "A mountain spirit. Walks fast and is good with customers.",
    "nekomata": "A cat with two tails. Picks plants and gets on with customers.",
    "rokurokubi": "A long-necked spirit. Good at picking plants and chopping wood.",
    "kamaitachi": "A wind weasel. The fastest walker, and good at chopping wood.",
    "nurikabe": "A living wall. Carries the most, and great at mining.",
    "karakasa": "A living umbrella. The best with customers.",
    "gashadokuro": "A giant skeleton. Chops, digs, and carries a lot.",
    "akaname": "A bathhouse goblin. The best cook.",
    "ittan_momen": "A flying cloth. Walks fast and is good with customers.",
    "tsuchigumo": "A giant spider. Great at mining, and carries a lot.",
    "hoo": "A lucky bird of fire. A good cook, polite to customers.",
    "umibozu": "A sea giant. Good at cooking and picking plants."
}


def merge_bonus(element, identity):
    out = {"carry_bonus": 0, "combat_damage": 0.0}
    for k, v in ELEMENT_BONUS[element].items():
        out[k] = out.get(k, 0) + v
    for k, v in identity.items():
        out[k] = out.get(k, 0) + v
    return out


def build_spirits():
    rows = []
    for s in SPIRITS:
        bonus = merge_bonus(s["element"], s["identity_bonus"])
        rows.append(
            {
                "id": s["id"],
                "name": s["name"],
                "element": s["element"],
                "role": s["role"],
                "silhouette": s["silhouette"],
                "summary": s["summary"],
                "shop": SHOP_LINES[s["id"]],
                "max_health": s["max_health"],
                "attack_range": s["attack_range"],
                "passive": s["passive"],
                "moves": s["moves"],
                "jobs": JOBS,
                "bonuses": bonus,
                "base_carry": 8,
                "base_speed": 4.4,
                "source": "SpiritRoster.kt sha256 67b28c79302071270c321f9a72fb82d0fa336840bec33605e09cc6dbcc3d37bb from Spirit-Arena-v0.2.79-Balance-Study.zip",
            }
        )
    if len(rows) != 24:
        raise SystemExit(f"expected 24 spirits, got {len(rows)}")
    ids = [r["id"] for r in rows]
    if len(set(ids)) != 24:
        raise SystemExit("duplicate spirit ids")
    for r in rows:
        if len(r["moves"]) != 3:
            raise SystemExit(f"{r['id']} does not have 3 moves")
    return rows


CONTENT = {
    "version": 1,
    "qualities": ["common", "fine", "superior", "masterwork", "legendary"],
    "quality_value": {"common": 1.0, "fine": 1.35, "superior": 1.75, "masterwork": 2.3, "legendary": 3.1},
    "quality_rank": {"common": 0, "fine": 1, "superior": 2, "masterwork": 3, "legendary": 4},
    "items": {
        "wood": {"name": "Meadow Wood", "cat": "resource", "value": 1, "xp": 0, "tags": ["wood", "resource"]},
        "stone": {"name": "Field Stone", "cat": "resource", "value": 1, "xp": 0, "tags": ["stone", "resource"]},
        "herb": {"name": "Meadow Herb", "cat": "resource", "value": 2, "xp": 0, "tags": ["herb", "resource"]},
        "iron_ore": {"name": "Iron Ore", "cat": "resource", "value": 3, "xp": 0, "tags": ["metal", "resource"]},
        "gold_ore": {"name": "Gold Ore", "cat": "resource", "value": 6, "xp": 0, "tags": ["metal", "resource"]},
        "crystal": {"name": "Raw Crystal", "cat": "resource", "value": 5, "xp": 0, "tags": ["crystal", "resource"]},
        "mushroom": {"name": "Whisper Mushroom", "cat": "resource", "value": 4, "xp": 0, "tags": ["herb", "resource"]},
        "rare_wood": {"name": "Whisperwood", "cat": "resource", "value": 4, "xp": 0, "tags": ["wood", "resource"]},
        "moonpetal": {"name": "Moonpetal", "cat": "resource", "value": 8, "xp": 0, "tags": ["herb", "spirit", "resource"]},
        "ember_ore": {"name": "Ember Ore", "cat": "resource", "value": 5, "xp": 0, "tags": ["metal", "resource"]},
        "plank": {"name": "Plank", "cat": "material", "value": 3, "xp": 1, "tags": ["wood", "material"]},
        "cut_stone": {"name": "Cut Stone", "cat": "material", "value": 3, "xp": 1, "tags": ["stone", "material"]},
        "charcoal": {"name": "Charcoal", "cat": "material", "value": 2, "xp": 1, "tags": ["fuel", "material"]},
        "iron_ingot": {"name": "Iron Ingot", "cat": "material", "value": 8, "xp": 2, "tags": ["metal", "material"]},
        "gold_ingot": {"name": "Gold Ingot", "cat": "material", "value": 16, "xp": 3, "tags": ["metal", "material"]},
        "crystal_shard": {"name": "Crystal Shard", "cat": "material", "value": 8, "xp": 2, "tags": ["crystal", "material"]},
        "dried_herb": {"name": "Dried Herb", "cat": "material", "value": 5, "xp": 1, "tags": ["herb", "material"]},
        "wooden_charm": {"name": "Wooden Charm", "cat": "product", "value": 12, "xp": 16, "tags": ["charm", "wood", "merchandise"]},
        "healing_potion": {"name": "Healing Potion", "cat": "product", "value": 28, "xp": 18, "tags": ["potion", "herb", "merchandise"]},
        "iron_blade": {"name": "Iron Blade", "cat": "product", "value": 36, "xp": 20, "tags": ["weapon", "metal", "merchandise"]},
        "lantern": {"name": "Crystal Lantern", "cat": "product", "value": 32, "xp": 18, "tags": ["decoration", "crystal", "merchandise"]},
        "spirit_staff": {"name": "Spirit Staff", "cat": "product", "value": 48, "xp": 24, "tags": ["staff", "crystal", "merchandise"]},
    },
    "recipes": {
        "planks": {"name": "Saw planks", "station": "sawmill", "magical": False, "time": 3.2, "in": {"wood": 2}, "out": "plank", "qty": 1},
        "cut_stone": {"name": "Cut stone", "station": "stonecutter", "magical": False, "time": 3.4, "in": {"stone": 2}, "out": "cut_stone", "qty": 1},
        "charcoal": {"name": "Char planks to charcoal", "station": "kiln", "magical": False, "time": 3.6, "in": {"wood": 2}, "out": "charcoal", "qty": 1},
        "dry_herb": {"name": "Dry herbs", "station": "bench", "magical": False, "time": 3.0, "in": {"herb": 2}, "out": "dried_herb", "qty": 1},
        "shards": {"name": "Split crystals", "station": "stonecutter", "magical": False, "time": 3.2, "in": {"crystal": 1}, "out": "crystal_shard", "qty": 1},
        "iron": {"name": "Smelt iron", "station": "kiln", "magical": False, "time": 5.0, "in": {"iron_ore": 2, "wood": 1}, "out": "iron_ingot", "qty": 1},
        "gold": {"name": "Smelt gold", "station": "forge", "magical": False, "time": 5.5, "in": {"gold_ore": 2, "charcoal": 1}, "out": "gold_ingot", "qty": 1},
        "charms": {"name": "Wooden charm", "station": "bench", "magical": False, "time": 4.0, "in": {"plank": 2}, "out": "wooden_charm", "qty": 1},
        "potion": {"name": "Healing potion", "station": "alchemy", "magical": True, "time": 6.0, "in": {"dried_herb": 1, "crystal_shard": 1}, "out": "healing_potion", "qty": 1},
        "blade": {"name": "Iron blade", "station": "forge", "magical": False, "time": 6.0, "in": {"iron_ingot": 2, "plank": 1}, "out": "iron_blade", "qty": 1},
        "lantern": {"name": "Crystal lantern", "station": "bench", "magical": False, "time": 5.0, "in": {"iron_ingot": 1, "crystal_shard": 1, "plank": 1}, "out": "lantern", "qty": 1},
        "staff_basic": {"name": "Spirit staff", "station": "workshop", "magical": True, "time": 7.0, "in": {"plank": 2, "crystal_shard": 1}, "out": "spirit_staff", "qty": 1},
    },
    "sigils": {
        "wood": {"resource": "wood", "region": ["meadow"], "nodes": 6, "node_max": 4, "regen": 18.0, "radius": 7.0},
        "stone": {"resource": "stone", "region": ["meadow"], "nodes": 5, "node_max": 4, "regen": 20.0, "radius": 6.5},
        "herb": {"resource": "herb", "region": ["meadow", "forest", "grove"], "nodes": 6, "node_max": 3, "regen": 16.0, "radius": 6.0},
        "iron": {"resource": "iron_ore", "region": ["meadow", "ember"], "nodes": 4, "node_max": 4, "regen": 24.0, "radius": 6.0},
        "gold": {"resource": "gold_ore", "region": ["meadow", "ember"], "nodes": 3, "node_max": 3, "regen": 30.0, "radius": 5.5},
        "crystal": {"resource": "crystal", "region": ["crystal", "grove"], "nodes": 4, "node_max": 3, "regen": 26.0, "radius": 6.0},
        "mushroom": {"resource": "mushroom", "region": ["forest"], "nodes": 5, "node_max": 3, "regen": 20.0, "radius": 6.0},
        "rare_wood": {"resource": "rare_wood", "region": ["forest"], "nodes": 4, "node_max": 3, "regen": 24.0, "radius": 7.0},
        "moonpetal": {"resource": "moonpetal", "region": ["grove"], "nodes": 3, "node_max": 2, "regen": 28.0, "radius": 5.5},
        "ember": {"resource": "ember_ore", "region": ["ember"], "nodes": 4, "node_max": 3, "regen": 26.0, "radius": 6.0},
    },
    "regions": {
        "meadow": {
            "name": "Mystical Meadow",
            "blurb": "Rolling grass, warm light, and the first sigils.",
            "unlocked": True,
            "bonus": "Balanced growth for wood, stone, and herbs.",
            "resources": ["wood", "stone", "herb", "iron_ore", "gold_ore"],
            "guardian": "Moss Warden",
            "enemy_hp": 70,
            "enemy_damage": 8,
            "enemy_count": 2,
            "reward_xp": 40,
            "reward_gold": 30,
        },
        "forest": {
            "name": "Whispering Forest",
            "blurb": "Rare wood and mushrooms under a close canopy.",
            "unlocked": False,
            "bonus": "Herb and wood regeneration is faster.",
            "resources": ["rare_wood", "mushroom", "herb"],
            "guardian": "Briar Stag",
            "enemy_hp": 110,
            "enemy_damage": 11,
            "enemy_count": 2,
            "reward_xp": 70,
            "reward_gold": 50,
            "requires": "meadow",
        },
        "crystal": {
            "name": "Crystal Valley",
            "blurb": "Faceted stone and slow, bright minerals.",
            "unlocked": False,
            "bonus": "Crystal nodes hold one extra harvest.",
            "resources": ["crystal"],
            "guardian": "Shard Beast",
            "enemy_hp": 140,
            "enemy_damage": 13,
            "enemy_count": 2,
            "reward_xp": 90,
            "reward_gold": 70,
            "requires": "forest",
        },
        "ember": {
            "name": "Ember Highlands",
            "blurb": "Metal veins in warm rock.",
            "unlocked": False,
            "bonus": "Kilns and forges in this region work faster.",
            "resources": ["iron_ore", "ember_ore", "gold_ore"],
            "guardian": "Cinder Brute",
            "enemy_hp": 170,
            "enemy_damage": 15,
            "enemy_count": 2,
            "reward_xp": 110,
            "reward_gold": 90,
            "requires": "crystal",
        },
        "grove": {
            "name": "Moonlit Grove",
            "blurb": "Spirit plants and a quiet oracle.",
            "unlocked": False,
            "bonus": "Research nearby finishes sooner.",
            "resources": ["moonpetal", "herb", "crystal"],
            "guardian": "Grove Oracle",
            "enemy_hp": 200,
            "enemy_damage": 16,
            "enemy_count": 3,
            "reward_xp": 140,
            "reward_gold": 120,
            "requires": "ember",
        },
    },
    "research": {
        "stone_lore": {
            "name": "Stone Lore",
            "branch": "Resource Magic",
            "desc": "Place stone sigils and build a stone cutter.",
            "cost": {"wood": 6},
            "gold": 20,
            "time": 18,
            "requires": [],
            "unlocks": ["sigil:stone", "piece:stonecutter"],
        },
        "herb_drying": {
            "name": "Herb Drying",
            "branch": "Manufacturing",
            "desc": "The bench can dry herbs.",
            "cost": {"herb": 4},
            "gold": 10,
            "time": 12,
            "requires": [],
            "unlocks": ["recipe:dry_herb"],
        },
        "kiln_fire": {
            "name": "Kiln Fire",
            "branch": "Manufacturing",
            "desc": "Build a kiln for charcoal and iron.",
            "cost": {"stone": 8, "wood": 4},
            "gold": 40,
            "time": 24,
            "requires": ["stone_lore"],
            "unlocks": ["piece:kiln", "sigil:iron", "recipe:charcoal", "recipe:iron"],
        },
        "forge_heart": {
            "name": "Forge Heart",
            "branch": "Manufacturing",
            "desc": "A forge for gold and blades. Fire spirits speed it.",
            "cost": {"iron_ore": 4, "stone": 6},
            "gold": 70,
            "time": 30,
            "requires": ["kiln_fire"],
            "unlocks": ["piece:forge", "sigil:gold", "recipe:gold", "recipe:blade"],
        },
        "alchemy": {
            "name": "Spirit Alchemy",
            "branch": "Manufacturing",
            "desc": "A magical station. It only brews while a spirit attends it.",
            "cost": {"dried_herb": 2, "crystal_shard": 1},
            "gold": 80,
            "time": 28,
            "requires": ["herb_drying"],
            "unlocks": ["piece:alchemy", "recipe:potion"],
        },
        "crystal_cut": {
            "name": "Crystal Cutting",
            "branch": "Resource Magic",
            "desc": "Unlock crystal work once the valley is known. The recipe is learned now; the valley still must be opened.",
            "cost": {"stone": 6, "herb": 4},
            "gold": 40,
            "time": 22,
            "requires": ["stone_lore"],
            "unlocks": ["sigil:crystal", "recipe:shards", "recipe:lantern"],
        },
        "deep_woods": {
            "name": "Deep Woods",
            "branch": "Resource Magic",
            "desc": "Mushroom and whisperwood sigils, after the forest guardian falls.",
            "cost": {"wood": 10, "herb": 4},
            "gold": 40,
            "time": 20,
            "requires": [],
            "unlocks": ["sigil:mushroom", "sigil:rare_wood"],
        },
        "moon_garden": {
            "name": "Moon Garden",
            "branch": "Resource Magic",
            "desc": "Moonpetal sigils for the grove.",
            "cost": {"herb": 8, "crystal": 2},
            "gold": 90,
            "time": 30,
            "requires": ["deep_woods"],
            "unlocks": ["sigil:moonpetal"],
        },
        "ember_vein": {
            "name": "Ember Vein",
            "branch": "Resource Magic",
            "desc": "Ember ore sigils for the highlands.",
            "cost": {"iron_ore": 4, "stone": 4},
            "gold": 60,
            "time": 24,
            "requires": ["kiln_fire"],
            "unlocks": ["sigil:ember"],
        },
        "carry_yokes": {
            "name": "Carry Yokes",
            "branch": "Spirit Mastery",
            "desc": "Every owned spirit carries two more units.",
            "cost": {"plank": 4, "herb": 2},
            "gold": 30,
            "time": 16,
            "requires": [],
            "unlocks": ["perk:carry"],
        },
        "quick_hands": {
            "name": "Quick Hands",
            "branch": "Spirit Mastery",
            "desc": "Harvesting and mining take less time.",
            "cost": {"plank": 4},
            "gold": 35,
            "time": 18,
            "requires": ["carry_yokes"],
            "unlocks": ["perk:haste"],
        },
        "delivery_pads": {
            "name": "Delivery Pads",
            "branch": "Arcane Logistics",
            "desc": "Magical pads shorten portal hauls.",
            "cost": {"crystal_shard": 2, "plank": 4},
            "gold": 80,
            "time": 26,
            "requires": ["crystal_cut"],
            "unlocks": ["piece:pad", "perk:fast_portal"],
        },
        "shop_chute": {
            "name": "Shop Chute",
            "branch": "Arcane Logistics",
            "desc": "Finished goods can slide to the shop without a spirit, slowly.",
            "cost": {"plank": 6, "iron_ingot": 1},
            "gold": 60,
            "time": 22,
            "requires": [],
            "unlocks": ["perk:chute"],
        },
        "enchanting": {
            "name": "Enchanting Altar",
            "branch": "Manufacturing",
            "desc": "A magical altar for component enchantments.",
            "cost": {"crystal_shard": 2, "moonpetal": 1},
            "gold": 100,
            "time": 30,
            "requires": ["alchemy"],
            "unlocks": ["piece:enchant"],
        },
        "artifact_workshop": {
            "name": "Artifact Workshop",
            "branch": "Manufacturing",
            "desc": "Magical workshop for staffs and designed goods.",
            "cost": {"plank": 6, "crystal_shard": 2, "iron_ingot": 1},
            "gold": 110,
            "time": 32,
            "requires": ["enchanting"],
            "unlocks": ["piece:workshop", "recipe:staff_basic"],
        },
        "commerce_ledgers": {
            "name": "Commerce Ledgers",
            "branch": "Commerce",
            "desc": "Category markups and clearer contract terms.",
            "cost": {"wooden_charm": 1},
            "gold": 25,
            "time": 14,
            "requires": [],
            "unlocks": ["perk:markup"],
        },
        "rare_commissions": {
            "name": "Rare Commissions",
            "branch": "Commerce",
            "desc": "Nobles and shamans post quality commissions.",
            "cost": {"healing_potion": 1},
            "gold": 40,
            "time": 18,
            "requires": ["commerce_ledgers"],
            "unlocks": ["perk:rare_contracts"],
        },
    },
    "pieces": {
        "floor": {"name": "Floor", "cost": 2, "blocks": False, "w": 2, "d": 2, "h": 0.2, "areas": ["shop", "meadow", "forest", "crystal", "ember", "grove"]},
        "wall": {"name": "Wall", "cost": 3, "blocks": True, "w": 2, "d": 0.4, "h": 2.6, "areas": ["shop"]},
        "roof": {"name": "Roof", "cost": 3, "blocks": False, "w": 2, "d": 2, "h": 0.2, "areas": ["shop"]},
        "window": {"name": "Window", "cost": 4, "blocks": True, "passage": False, "w": 2, "d": 0.3, "h": 2.6, "areas": ["shop"]},
        "door": {"name": "Door", "cost": 4, "blocks": True, "passage": True, "w": 2, "d": 0.3, "h": 2.6, "areas": ["shop"]},
        "stairs": {"name": "Stairs", "cost": 8, "blocks": False, "stair": True, "w": 2, "d": 2, "h": 1.2, "areas": ["shop"]},
        "balcony": {"name": "Balcony", "cost": 5, "blocks": False, "w": 2, "d": 2, "h": 0.2, "areas": ["shop"]},
        "shelf": {"name": "Shelf", "cost": 10, "blocks": False, "display": True, "capacity": 8, "w": 2, "d": 0.6, "h": 1.6, "areas": ["shop"]},
        "short_shelf": {"name": "Short shelf", "cost": 8, "blocks": False, "display": True, "capacity": 6, "w": 1.2, "d": 0.48, "h": 0.9, "areas": ["shop"]},
        "counter": {"name": "Counter", "cost": 12, "blocks": True, "w": 2, "d": 0.8, "h": 1.0, "areas": ["shop"]},
        "register": {"name": "Register", "cost": 15, "blocks": False, "register": True, "w": 0.8, "d": 0.6, "h": 1.0, "areas": ["shop"]},
        "storage": {"name": "Storage", "cost": 18, "blocks": True, "storage": True, "capacity": 48, "w": 1.6, "d": 1.2, "h": 1.4, "areas": ["shop", "meadow", "forest", "crystal", "ember", "grove"]},
        "display": {"name": "Display plinth", "cost": 12, "blocks": False, "display": True, "capacity": 4, "w": 1.0, "d": 1.0, "h": 1.1, "areas": ["shop"]},
        "light": {"name": "Lantern post", "cost": 6, "blocks": False, "w": 0.4, "d": 0.4, "h": 2.0, "areas": ["shop", "meadow", "forest", "crystal", "ember", "grove"]},
        "furniture": {"name": "Bench seat", "cost": 6, "blocks": True, "w": 1.4, "d": 0.5, "h": 0.6, "areas": ["shop", "meadow"]},
        "decor": {"name": "Planter", "cost": 4, "blocks": False, "w": 0.6, "d": 0.6, "h": 0.5, "areas": ["shop", "meadow", "forest", "crystal", "ember", "grove"]},
        "sign": {"name": "Sign", "cost": 5, "blocks": False, "w": 1.2, "d": 0.2, "h": 1.4, "areas": ["shop", "meadow"]},
        "road": {"name": "Path", "cost": 1, "blocks": False, "road": True, "w": 2, "d": 2, "h": 0.05, "areas": ["meadow", "forest", "crystal", "ember", "grove"]},
        "sanctuary": {"name": "Spirit Sanctuary", "cost": 0, "blocks": False, "sanctuary": True, "w": 3, "d": 3, "h": 0.4, "areas": ["meadow"]},
        "research_desk": {"name": "Research desk", "cost": 20, "blocks": False, "research": True, "w": 1.6, "d": 0.8, "h": 1.0, "areas": ["meadow", "grove"]},
        "impossible_door": {"name": "Impossible Door", "cost": 0, "blocks": False, "portal": True, "w": 1.6, "d": 0.4, "h": 2.8, "areas": ["shop"]},
        "sawmill": {"name": "Sawmill", "cost": 40, "blocks": True, "station": "sawmill", "w": 2.2, "d": 1.6, "h": 1.6, "areas": ["meadow", "forest"]},
        "stonecutter": {"name": "Stone cutter", "cost": 40, "blocks": True, "station": "stonecutter", "w": 2.0, "d": 1.6, "h": 1.5, "areas": ["meadow", "crystal"], "unlock": "piece:stonecutter"},
        "kiln": {"name": "Kiln", "cost": 55, "blocks": True, "station": "kiln", "w": 1.8, "d": 1.8, "h": 2.0, "areas": ["meadow", "ember"], "unlock": "piece:kiln"},
        "bench": {"name": "Woodworking bench", "cost": 30, "blocks": True, "station": "bench", "w": 1.8, "d": 0.8, "h": 1.0, "areas": ["meadow", "shop"]},
        "forge": {"name": "Forge", "cost": 70, "blocks": True, "station": "forge", "w": 2.0, "d": 1.6, "h": 1.6, "areas": ["meadow", "ember"], "unlock": "piece:forge"},
        "alchemy": {"name": "Alchemy station", "cost": 80, "blocks": True, "station": "alchemy", "magical": True, "w": 1.6, "d": 1.2, "h": 1.4, "areas": ["meadow", "grove"], "unlock": "piece:alchemy"},
        "enchant": {"name": "Enchanting altar", "cost": 90, "blocks": False, "station": "enchant", "magical": True, "w": 1.8, "d": 1.8, "h": 1.2, "areas": ["meadow", "grove"], "unlock": "piece:enchant"},
        "workshop": {"name": "Artifact workshop", "cost": 100, "blocks": True, "station": "workshop", "magical": True, "w": 2.4, "d": 1.8, "h": 1.8, "areas": ["meadow"], "unlock": "piece:workshop"},
        "spirit_forge": {"name": "Spirit forge", "cost": 110, "blocks": True, "station": "forge", "magical": True, "w": 2.2, "d": 1.8, "h": 1.8, "areas": ["ember", "meadow"], "unlock": "piece:forge"},
        "pad": {"name": "Delivery pad", "cost": 40, "blocks": False, "pad": True, "w": 1.4, "d": 1.4, "h": 0.15, "areas": ["shop", "meadow", "forest", "crystal", "ember", "grove"], "unlock": "piece:pad"},
        "sigil_wood": {"name": "Wood sigil", "cost": 15, "blocks": False, "sigil": "wood", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["meadow"]},
        "sigil_stone": {"name": "Stone sigil", "cost": 20, "blocks": False, "sigil": "stone", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["meadow"], "unlock": "sigil:stone"},
        "sigil_herb": {"name": "Herbal sigil", "cost": 15, "blocks": False, "sigil": "herb", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["meadow", "forest", "grove"]},
        "sigil_iron": {"name": "Iron sigil", "cost": 30, "blocks": False, "sigil": "iron", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["meadow", "ember"], "unlock": "sigil:iron"},
        "sigil_gold": {"name": "Gold sigil", "cost": 50, "blocks": False, "sigil": "gold", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["meadow", "ember"], "unlock": "sigil:gold"},
        "sigil_crystal": {"name": "Crystal sigil", "cost": 40, "blocks": False, "sigil": "crystal", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["crystal", "grove"], "unlock": "sigil:crystal"},
        "sigil_mushroom": {"name": "Mushroom sigil", "cost": 25, "blocks": False, "sigil": "mushroom", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["forest"], "unlock": "sigil:mushroom"},
        "sigil_rare_wood": {"name": "Whisperwood sigil", "cost": 30, "blocks": False, "sigil": "rare_wood", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["forest"], "unlock": "sigil:rare_wood"},
        "sigil_moonpetal": {"name": "Moonpetal sigil", "cost": 45, "blocks": False, "sigil": "moonpetal", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["grove"], "unlock": "sigil:moonpetal"},
        "sigil_ember": {"name": "Ember sigil", "cost": 35, "blocks": False, "sigil": "ember", "w": 1.2, "d": 1.2, "h": 0.4, "areas": ["ember"], "unlock": "sigil:ember"},
    },
    "components": {
        "base": [
            {"id": "wood", "name": "Wood shaft", "inputs": {"plank": 2}, "tags": ["wood"]},
            {"id": "metal", "name": "Metal shaft", "inputs": {"iron_ingot": 1}, "tags": ["metal"]},
            {"id": "bone", "name": "Bone shaft", "inputs": {"dried_herb": 1, "plank": 1}, "tags": ["spirit"]},
        ],
        "core": [
            {"id": "none", "name": "No core", "inputs": {}, "tags": []},
            {"id": "crystal", "name": "Crystal core", "inputs": {"crystal_shard": 1}, "tags": ["crystal"]},
            {"id": "herb", "name": "Herb core", "inputs": {"dried_herb": 1}, "tags": ["herb"]},
        ],
        "enchant": [
            {"id": "none", "name": "Unenchanted", "inputs": {}, "element": ""},
            {"id": "fire", "name": "Fire enchantment", "inputs": {"charcoal": 1}, "element": "fire"},
            {"id": "water", "name": "Water enchantment", "inputs": {"herb": 2}, "element": "water"},
            {"id": "earth", "name": "Earth enchantment", "inputs": {"cut_stone": 1}, "element": "earth"},
            {"id": "light", "name": "Light enchantment", "inputs": {"crystal_shard": 1}, "element": "light"},
            {"id": "shadow", "name": "Shadow enchantment", "inputs": {"mushroom": 1}, "element": "shadow"},
        ],
        "fitting": [
            {"id": "plain", "name": "Plain fittings", "inputs": {}, "value": 0},
            {"id": "carved", "name": "Carved fittings", "inputs": {"plank": 1}, "value": 4},
            {"id": "gilded", "name": "Gilded fittings", "inputs": {"gold_ingot": 1}, "value": 14},
        ],
        "rune": [
            {"id": "none", "name": "No rune", "inputs": {}, "value": 0},
            {"id": "swift", "name": "Swift rune", "inputs": {"dried_herb": 1}, "value": 6},
            {"id": "ward", "name": "Ward rune", "inputs": {"cut_stone": 1}, "value": 6},
            {"id": "fortune", "name": "Fortune rune", "inputs": {"crystal_shard": 1}, "value": 10},
        ],
    },
    "customers": [
        {"type": "villager", "weight": 5, "budget": [20, 55], "tags": ["charm", "wood", "herb", "merchandise"], "patience": 28, "hours": [8, 18]},
        {"type": "adventurer", "weight": 3, "budget": [20, 70], "tags": ["weapon", "potion", "staff"], "patience": 22, "hours": [10, 22]},
        {"type": "mage", "weight": 2, "budget": [24, 90], "tags": ["potion", "crystal", "staff", "spirit"], "patience": 26, "hours": [12, 23]},
        {"type": "noble", "weight": 1, "budget": [40, 140], "tags": ["decoration", "charm", "staff"], "patience": 18, "hours": [11, 17]},
        {"type": "shaman", "weight": 1, "budget": [20, 100], "tags": ["spirit", "staff", "herb", "charm"], "patience": 30, "hours": [0, 24]},
    ],
    "start_unlocked": [
        "sigil:wood",
        "sigil:herb",
        "recipe:planks",
        "recipe:charms",
        "piece:floor",
        "piece:wall",
        "piece:roof",
        "piece:window",
        "piece:door",
        "piece:stairs",
        "piece:balcony",
        "piece:shelf",
        "piece:counter",
        "piece:register",
        "piece:storage",
        "piece:display",
        "piece:light",
        "piece:furniture",
        "piece:decor",
        "piece:sign",
        "piece:road",
        "piece:sanctuary",
        "piece:research_desk",
        "piece:impossible_door",
        "piece:sawmill",
        "piece:bench",
    ],
    "economy": {
        "start_gold": 0,
        "start_reputation": 12,
        "xp_base": 30,
        "xp_per_level": 18,
        "min_price_ratio": 0.5,
        "max_price_ratio": 3.0,
        "portal_seconds": 3.2,
        "fast_portal_seconds": 0.6,
        "clock_scale": 120,
        "day_length_hours": 24,
    },
}


def main():
    spirits = build_spirits()
    (ROOT / "data").mkdir(exist_ok=True)
    (ROOT / "data" / "spirits.json").write_text(json.dumps({"spirits": spirits}, indent=2), encoding="utf-8")
    # data/content.json has grown past the CONTENT table in this file and is now
    # edited by hand, so only an explicit --content writes over it.
    if "--content" in sys.argv:
        (ROOT / "data" / "content.json").write_text(json.dumps(CONTENT, indent=2), encoding="utf-8")
    print(f"wrote {len(spirits)} spirits")


if __name__ == "__main__":
    main()
