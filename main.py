# main.py - entry point: prints all query results, then generates all plots
# main() : calls the analysis functions, prints them, then calls the plot functions

from analysis import get_success_rate, get_outcome_distribution, get_adverse_events, get_success_rate_by_age_group, get_adverse_event_rate
from visualise import plot_success_rate, plot_outcome_distribution, plot_adverse_events, plot_success_rate_by_age_group
def main():
    """
    Run the whole analysis: print every query result, then generate all 4 plots.

    Parameters: none
    Returns: none (prints the tables and saves the plots to plots/)
    """
    
    print("SUCCESS RATE PER DRUG")
    print(get_success_rate())
    print("\nOUTCOME DISTRIBUTION")
    print(get_outcome_distribution())
    print("\nADVERSE EVENT PER DRUG")
    print(get_adverse_events())
    print("\nSUCCESS RATE BY AGE GROUP")
    print(get_success_rate_by_age_group())
    print("\nADVERSE EVENT RATE PER DRUG")
    print(get_adverse_event_rate())
    print("\nGENERATING PLOTS")
    plot_success_rate()
    plot_outcome_distribution()
    plot_adverse_events()
    plot_success_rate_by_age_group()
    print("All 4 plots saved to plots/")
if __name__ == "__main__":
    main()