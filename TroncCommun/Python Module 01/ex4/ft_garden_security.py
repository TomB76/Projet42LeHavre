#!/usr/bin/env python3

# ************************************************************************* #
#                                                                           #
#                                                      :::      ::::::::    #
#  ft_garden_security.py                             :+:      :+:    :+:    #
#                                                  +:+ +:+         +:+      #
#  By: tobillet <tobillet@student.42lehavre.fr   +#+  +:+       +#+         #
#                                              +#+#+#+#+#+   +#+            #
#  Created: 2026/11/24 11:12:04 by tobillet        #+#    #+#               #
#  Updated: 2026/11/24 11:12:05 by tobillet        ###   ########.fr        #
#                                                                           #
# ************************************************************************* #


class Plant:
    def __init__(
        self, name: str, height: float, age: int, growth_rate: float = 0.8
    ) -> None:
        self._name = name
        self._height = 0.0
        self._age = 0
        self._growth_rate = growth_rate
        self.set_height(height)
        self.set_age(age)

    def set_height(self, height: float) -> bool:
        if height < 0:
            print(f"{self._name}: Error, height can't be negative")
            return False
        self._height = height
        return True

    def set_age(self, age: int) -> bool:
        if age < 0:
            print(f"{self._name}: Error, age can't be negative")
            return False
        self._age = age
        return True

    def get_height(self) -> float:
        return self._height

    def get_age(self) -> int:
        return self._age

    def show(self) -> None:
        print(f"{self._name}: {self._height:.1f}cm, {self._age} days old")

    def grow(self) -> None:
        self._height += self._growth_rate

    def age(self) -> None:
        self._age += 1


def main() -> None:
    print("=== Garden Security System ===")
    plant = Plant("Rose", 15.0, 10)
    print("Plant created:", end=" ")
    plant.show()
    print()

    if plant.set_height(25):
        print(f"Height updated: {plant.get_height()}cm")
    if plant.set_age(30):
        print(f"Age updated: {plant.get_age()} days")
    print()

    if not plant.set_height(-5):
        print("Height update rejected")
    if not plant.set_age(-1):
        print("Age update rejected")
    print()

    print("Current state:", end=" ")
    plant.show()


if __name__ == "__main__":
    main()
