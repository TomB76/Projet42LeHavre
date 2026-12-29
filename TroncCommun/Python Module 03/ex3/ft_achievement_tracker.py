import random

ACHIEVEMENTS = [
    "Crafting Genius",
    "World Savior",
    "Master Explorer",
    "Collector Supreme",
    "Untouchable",
    "Boss Slayer",
    "Strategist",
    "Unstoppable",
    "Speed Runner",
    "Survivor",
    "Treasure Hunter",
    "First Steps",
    "Sharp Mind",
    "Hidden Path Finder",
]


def gen_player_achievements() -> set[str]:
    count = random.randint(5, 9)
    return set(random.sample(ACHIEVEMENTS, count))


names = ["Alice", "Bob", "Charlie", "Dylan"]
player_sets: list[set[str]] = []
for name in names:
    player_sets.append(gen_player_achievements())

all_distinct: set[str] = set()
for achievements in player_sets:
    all_distinct = all_distinct.union(achievements)

common: set[str] = set(player_sets[0])
for achievements in player_sets[1:]:
    common = common.intersection(achievements)

only_sets: list[set[str]] = []
missing_sets: list[set[str]] = []
everyone: set[str] = set(ACHIEVEMENTS)

i = 0
while i < len(names):
    others: set[str] = set()
    j = 0
    while j < len(names):
        if i != j:
            others = others.union(player_sets[j])
        j += 1
    only_sets.append(player_sets[i].difference(others))
    missing_sets.append(everyone.difference(player_sets[i]))
    i += 1

print("=== Achievement Tracker System ===")
print()
i = 0
while i < len(names):
    print(f"Player {names[i]}: {player_sets[i]}")
    i += 1
print()
print(f"All distinct achievements: {all_distinct}")
print()
print(f"Common achievements: {common}")
print()
i = 0
while i < len(names):
    print(f"Only {names[i]} has: {only_sets[i]}")
    i += 1
print()
i = 0
while i < len(names):
    print(f"{names[i]} is missing: {missing_sets[i]}")
    i += 1
