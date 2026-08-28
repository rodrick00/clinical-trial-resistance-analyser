import matplotlib.pyplot as plt
from analysis import get_success_rate, get_outcome_distribution, get_adverse_events

def plot_success_rate():
    df = get_success_rate()
    plt.figure(figsize=(8,5))
    plt.bar(df["drug_name"], df["success_rate"], color="steelblue")
    plt.title("Success Rate per Drug")
    plt.xlabel("Drug")
    plt.ylabel("Success Rate (%)")
    plt.xticks(rotation=30)
    plt.tight_layout()
    plt.savefig("plots/success_rate_per_drug.png")

def plot_outcome_distribution():
    df = get_outcome_distribution()
    plt.figure(figsize=(6,6))
    plt.pie(df["count"], labels=df["result"], autopct="%1.1f%%")
    plt.title("Outcome Distribution")
    plt.tight_layout()
    plt.savefig("plots/outcome_distribution.png")

def plot_adverse_events():
    df = get_adverse_events()
    plt.figure(figsize=(8,5))
    plt.bar(df["drug_name"], df["adverse_event_count"], color="indianred")
    plt.title("Adverse Events per Drug")
    plt.xlabel("Drug")
    plt.ylabel("Number of Adverse Events")
    plt.xticks(rotation=30)
    plt.tight_layout()
    plt.savefig("plots/adverse_events_per_drug.png")

if __name__ == "__main__":
    plot_success_rate()
    plot_outcome_distribution()
    plot_adverse_events()
    print("All 3 plots saved to plots/")