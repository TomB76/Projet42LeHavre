import sys
import typing


def transform_data(content: str) -> str:
    if content == "":
        return ""
    lines: list[str] = content.splitlines()
    transformed_lines: list[str] = []
    for line in lines:
        transformed_lines.append(line + "#")
    transformed: str = "\n".join(transformed_lines)
    if content.endswith("\n"):
        transformed += "\n"
    return transformed


def main() -> None:
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <file>")
        return

    filename: str = sys.argv[1]
    print("=== Cyber Archives Recovery & Preservation ===")
    print(f"Accessing file '{filename}'")

    try:
        read_file: typing.IO[str] = open(filename, "r")
    except OSError as error:
        print(f"Error opening file '{filename}': {error}")
        return

    try:
        content: str = read_file.read()
    except (OSError, UnicodeError) as error:
        read_file.close()
        print(f"Error reading file '{filename}': {error}")
        return
    read_file.close()

    print("---\n")
    print(content)
    print("---")
    print(f"File '{filename}' closed.")

    transformed: str = transform_data(content)
    print("\nTransform data:")
    print("---\n")
    print(transformed)
    print("---")

    try:
        new_filename: str = input(
            "Enter new file name (or empty): "
        ).strip()
    except EOFError:
        new_filename = ""

    if new_filename == "":
        print("Not saving data.")
        return

    print(f"Saving data to '{new_filename}'")
    try:
        write_file: typing.IO[str] = open(new_filename, "w")
    except OSError as error:
        print(f"Error opening file '{new_filename}': {error}")
        print("Data not saved.")
        return

    try:
        write_file.write(transformed)
    except OSError as error:
        print(f"Error writing file '{new_filename}': {error}")
        print("Data not saved.")
        return
    finally:
        write_file.close()

    print(f"Data saved in file '{new_filename}'.")


if __name__ == "__main__":
    main()
