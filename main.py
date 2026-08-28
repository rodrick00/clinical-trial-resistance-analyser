from analysis import get_success_rate, get_outcome_distribution, get_adverse_events
from visualise import plot_success_rate, plot_outcome_distribution, plot_adverse_events
def main():
    print("SUCCESS RATE PER DRUG")
    print(get_success_rate())
    print("\nOUTCOME DISTRIBUTION")
    print(get_outcome_distribution())
    print("\nADVERSE EVENT PER DRUG")
    print(get_adverse_events())
    print("\nGENERATING PLOTS")
    plot_success_rate()
    plot_outcome_distribution()
    plot_adverse_events()
    print("All 3 plots saved to plots/")
if __name__ == "__main__":
    main()