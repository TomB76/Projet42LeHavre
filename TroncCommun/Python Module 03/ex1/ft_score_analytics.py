import sys

print("=== Player Score Analytics ===")

scores = []
for arg in sys.argv[1:]:
    try:
        scores.append(int(arg))
    except ValueError:
        print(f"Invalid parameter: '{arg}'")

if len(scores) == 0:
    print("No scores provided. Usage: python3 ft_score_analytics.py "
          "<score1> <score2> ...")
else:
    total = sum(scores)
    print("Scores processed:", scores)
    print("Total players:", len(scores))
    print("Total score:", total)
    print("Average score:", total / len(scores))
    print("High score:", max(scores))
    print("Low score:", min(scores))
    print("Score range:", max(scores) - min(scores))
