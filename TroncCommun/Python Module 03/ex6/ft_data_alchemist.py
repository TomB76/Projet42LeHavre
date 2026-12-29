import random

print("=== Game Data Alchemist ===")
print()

players = [
    "Alice", "bob", "Charlie", "dylan", "Emma",
    "Gregory", "john", "kevin", "Liam"
]
capitalized_names = [name.capitalize() for name in players]
capitalized_only = [name for name in players if name == name.capitalize()]

print("Initial list of players:", players)
print("New list with all names capitalized:", capitalized_names)
print("New list of capitalized names only:", capitalized_only)
print()

scores = {name: random.randint(0, 1000) for name in capitalized_names}
print("Score dict:", scores)

average = sum(scores.values()) / len(scores)
print("Score average is", round(average, 2))

high_scores = {n: s for n, s in scores.items() if s > average}
print("High scores:", high_scores)
