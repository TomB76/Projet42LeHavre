#!/usr/bin/env python3

# ************************************************************************* #
#                                                                           #
#                                                      :::      ::::::::    #
#  ft_plant_growth.py                                :+:      :+:    :+:    #
#                                                  +:+ +:+         +:+      #
#  By: tobillet <tobillet@student.42lehavre.fr   +#+  +:+       +#+         #
#                                              +#+#+#+#+#+   +#+            #
#  Created: 2026/11/24 11:11:57 by tobillet        #+#    #+#               #
#  Updated: 2026/11/24 11:11:57 by tobillet        ###   ########.fr        #
#                                                                           #
# ************************************************************************* #

class Plant:
    def __init__(
        self, name: str, height: float, age: int, growth_rate: float = 0.8
    ) -> None:
        self.name = name
        self.height = height
        self.age_days = age
        self.growth_rate = growth_rate

    def show(self) -> None:
        height = round(self.height, 1)
        print(f"{self.name}: {height}cm, {self.age_days} days old")

    def grow(self) -> None:
        self.height += self.growth_rate

    def age(self) -> None:
        self.age_days += 1


def main() -> None:
    plant = Plant("Rose", 25.0, 30)
    start_height = plant.height

    print("=== Garden Plant Growth ===")
    plant.show()

    for day in range(1, 8):
        plant.grow()
        plant.age()
        print(f"=== Day {day} ===")
        plant.show()

    print(f"Growth this week: {round(plant.height - start_height, 1)}cm")


if __name__ == "__main__":
    main()
