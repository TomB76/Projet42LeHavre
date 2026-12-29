import random
import typing

PLAYERS = ["alice", "bob", "charlie", "dylan"]
ACTIONS = [
    "run",
    "eat",
    "sleep",
    "grab",
    "move",
    "climb",
    "swim",
    "release",
    "use",
]


def gen_event() -> typing.Generator[tuple[str, str], None, None]:
    while True:
        yield (random.choice(PLAYERS), random.choice(ACTIONS))


def consume_event(
    events: list[tuple[str, str]],
) -> typing.Generator[tuple[str, str], None, None]:
    while len(events) > 0:
        index = random.randint(0, len(events) - 1)
        yield events.pop(index)


print("=== Game Data Stream Processor ===")
stream = gen_event()
for i in range(1000):
    player, action = next(stream)
    print(f"Event {i}: Player {player} did action {action}")

events = [next(stream) for _ in range(10)]
print(f"Built list of 10 events: {events}")

for event in consume_event(events):
    print(f"Got event from list: {event}")
    print(f"Remains in list: {events}")
