# visualise.py - turns analysis.py DataFrames into PNG plots saved in plots/
# plot_success_rate()         : bar chart of success rate per drug
# plot_outcome_distribution() : pie chart of all outcomes
# plot_adverse_events()       : bar chart of adverse events per drug
# plot_age_group_success()    : bar chart of success rate for patients under 40 vs 40 and over

import matplotlib.pyplot as plt
from analysis import get_success_rate, get_outcome_distribution, get_adverse_events, get_success_rate_by_age_group

def plot_success_rate():
    """
    Draw a bar chart of the success rate of each drug and save it to plots/.
    Parameters: none
    Returns: none (saves plots/success_rate_per_drug.png)
    """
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
    """
    Draw a pie chart of the share of Resistant, Intermediate and Susceptible
    outcomes and save it to plots/.

    Parameters: none
    Returns: none (saves plots/outcome_distribution.png)
    """
    df = get_outcome_distribution()
    plt.figure(figsize=(6,6))
    plt.pie(df["count"], labels=df["result"], autopct="%1.1f%%")
    plt.title("Outcome Distribution")
    plt.tight_layout()
    plt.savefig("plots/outcome_distribution.png")

def plot_adverse_events():
    """
    Draw a bar chart of the number of adverse events per drug and save it to plots/.

    Parameters: none
    Returns: none (saves plots/adverse_events_per_drug.png)
    """
    df = get_adverse_events()
    """
    Draw a bar chart of the number of adverse events per drug and save it to plots/.
    Parameters: none
    Returns: none (saves plots/adverse_events_per_drug.png)
    """
    plt.figure(figsize=(8,5))
    plt.bar(df["drug_name"], df["adverse_event_count"], color="indianred")
    plt.title("Adverse Events per Drug")
    plt.xlabel("Drug")
    plt.ylabel("Number of Adverse Events")
    plt.xticks(rotation=30)
    plt.tight_layout()
    plt.savefig("plots/adverse_events_per_drug.png")

def plot_success_rate_by_age_group():
    """
    Draw a bar chart comparing treatment success rate for patients under 40 and patients 40 or older,and save it 
    to plots/.
    Parameters: none
    Returns: none (saves plots/age_group_success.png)
    """
    df = get_success_rate_by_age_group()
    plt.figure(figsize=(7,5))
    plt.bar(df["age_group"],df["success_rate"],color=["steelblue","salmon"])
    plt.title("Treatment Success Rate by Patient's Age Group")
    plt.xlabel("Age Group")
    plt.ylabel("Success Rate (%)")
    plt.ylim(0,100)
    plt.tight_layout()
    plt.savefig("plots/age_group_success.png")

if __name__ == "__main__":
    plot_success_rate()
    plot_outcome_distribution()
    plot_adverse_events()
    plot_success_rate_by_age_group()
    print("All 4 plots saved to plots/")