def secure_archive(
    filename: str,
    action: str = "read",
    content: str = "",
) -> tuple[bool, str]:
    if action == "read":
        try:
            with open(filename, "r") as read_file:
                data = read_file.read()
            return True, data
        except (OSError, UnicodeError) as error:
            return False, str(error)

    if action == "write":
        try:
            with open(filename, "w") as write_file:
                write_file.write(content)
            return True, "Content successfully written to file"
        except (OSError, UnicodeError) as error:
            return False, str(error)

    return False, f"Unknown action: {action}"


def main() -> None:
    print("=== Cyber Archives Security ===")
    print()

    print("Using 'secure_archive' to read from a nonexistent file:")
    print(secure_archive("/not/existing/file"))
    print()

    print("Using 'secure_archive' to read from an inaccessible file:")
    print(secure_archive("/etc/master.passwd"))
    print()

    print("Using 'secure_archive' to read from a regular file:")
    success, data = secure_archive("ancient_fragment.txt")
    print((success, data))
    print()

    print("Using 'secure_archive' to write previous content to a new file:")
    print(secure_archive("new_archive.txt", "write", data))


if __name__ == "__main__":
    main()
