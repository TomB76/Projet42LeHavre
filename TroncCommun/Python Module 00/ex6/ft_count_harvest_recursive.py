def ft_count_harvest_recursive():
    until_harvest = int(input("Days until harvest: "))

    def count(day):
        if day <= until_harvest:
            print("Day", day)
            count(day + 1)
        else:
            print("Harvest time!")

    count(1)
