import sys

print("=== Inventory System Analysis ===")

inventory: dict[str, int] = {}

for parameter in sys.argv[1:]:
    parts = parameter.split(":")
    if len(parts) != 2:
        print(f"Error - invalid parameter '{parameter}'")
        continue
    name = parts[0]
    quantity_text = parts[1]
    if name in inventory:
        print(f"Redundant item '{name}' - discarding")
        continue
    try:
        quantity = int(quantity_text)
    except ValueError as e:
        print(f"Quantity error for '{name}': {e}")
        continue
    inventory[name] = quantity

print("Got inventory:", inventory)
print("Item list:", list(inventory.keys()))

total = sum(inventory.values())
print(f"Total quantity of the {len(inventory)} items: {total}")

if total > 0:
    for item in inventory.keys():
        percent = round(inventory[item] / total * 100, 1)
        print(f"Item {item} represents {percent}%")

    most_item = ""
    least_item = ""
    most_quantity = 0
    least_quantity = 0
    first = True
    for item in inventory.keys():
        quantity = inventory[item]
        if first:
            most_item = item
            least_item = item
            most_quantity = quantity
            least_quantity = quantity
            first = False
        else:
            if quantity > most_quantity:
                most_item = item
                most_quantity = quantity
            if quantity < least_quantity:
                least_item = item
                least_quantity = quantity
    print(f"Item most abundant: {most_item} with quantity {most_quantity}")
    print(f"Item least abundant: {least_item} with quantity {least_quantity}")

inventory.update({"magic_item": 1})
print("Updated inventory:", inventory)
