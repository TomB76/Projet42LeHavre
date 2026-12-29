import math

PROMPT = "Enter new coordinates as floats in format 'x,y,z': "


def get_player_pos() -> tuple[float, float, float]:
    while True:
        parts = input(PROMPT).split(",")
        try:
            x_raw, y_raw, z_raw = parts
        except ValueError:
            print("Invalid syntax")
            continue
        try:
            x = float(x_raw)
        except ValueError as e:
            print(f"Error on parameter '{x_raw}': {e}")
            continue
        try:
            y = float(y_raw)
        except ValueError as e:
            print(f"Error on parameter '{y_raw}': {e}")
            continue
        try:
            z = float(z_raw)
        except ValueError as e:
            print(f"Error on parameter '{z_raw}': {e}")
            continue
        return (x, y, z)


print("=== Game Coordinate System ===")
print()
print("Get a first set of coordinates")
first = get_player_pos()
print(f"Got a first tuple: {first}")
print(f"It includes: X={first[0]}, Y={first[1]}, Z={first[2]}")
distance_center = math.sqrt(
    first[0] ** 2 + first[1] ** 2 + first[2] ** 2
)
print(f"Distance to center: {round(distance_center, 4)}")
print()
print("Get a second set of coordinates")
second = get_player_pos()
distance_between = math.sqrt(
    (second[0] - first[0]) ** 2
    + (second[1] - first[1]) ** 2
    + (second[2] - first[2]) ** 2
)
print(
    "Distance between the 2 sets of coordinates: "
    f"{round(distance_between, 4)}"
)
