import pandas as pd
 
matches = pd.read_excel("Book1.xlsx", sheet_name="Matches_2023")
deliveries = pd.read_excel("Book1.xlsx", sheet_name="Deliveries_2023")
 
# --- teams.csv ---
teams_set = set()
for t in matches["teams"]:
    teams_set.update([x.strip() for x in t.split(",")])
teams_df = pd.DataFrame({"team_name": sorted(teams_set)})
teams_df.insert(0, "team_id", range(1, len(teams_df) + 1))
teams_df.to_csv("teams.csv", index=False)
team_map = dict(zip(teams_df.team_name, teams_df.team_id))
 
# --- venues.csv ---
venues_df = matches[["venue", "city"]].drop_duplicates().reset_index(drop=True)
venues_df.insert(0, "venue_id", range(1, len(venues_df) + 1))
venues_df.rename(columns={"venue": "venue_name"}, inplace=True)
venues_df.to_csv("venues.csv", index=False)
venue_map = dict(zip(venues_df.venue_name, venues_df.venue_id))
 
# --- players.csv ---
players_set = set(deliveries["batter"]) | set(deliveries["bowler"]) | set(deliveries["player_out"].dropna())
players_df = pd.DataFrame({"player_name": sorted(players_set)})
players_df.insert(0, "player_id", range(1, len(players_df) + 1))
players_df.to_csv("players.csv", index=False)
player_map = dict(zip(players_df.player_name, players_df.player_id))
 
# --- matches.csv ---
def split_teams(t):
    a, b = [x.strip() for x in t.split(",")]
    return a, b
 
rows = []
for _, r in matches.iterrows():
    t1, t2 = split_teams(r["teams"])
    rows.append({
        "match_id": r["Match_Id"],
        "match_date": r["match_date"],
        "venue_id": venue_map[r["venue"]],
        "team1_id": team_map[t1],
        "team2_id": team_map[t2],
        "toss_winner_id": team_map.get(r["Toss_winner"]),
        "winner_id": team_map.get(r["winner"]) if pd.notna(r["winner"]) else None,
    })
pd.DataFrame(rows).to_csv("matches_clean.csv", index=False)
 
# --- deliveries_clean.csv ---
deliveries_clean = pd.DataFrame({
    "match_id": deliveries["Match_Id"],
    "batting_team_id": deliveries["team"].map(team_map),
    "over_number": deliveries["over"],
    "batter_id": deliveries["batter"].map(player_map),
    "bowler_id": deliveries["bowler"].map(player_map),
    "runs_scored": deliveries["runs_scored"],
    "total_runs": deliveries["total_runs"],
    "player_out_id": deliveries["player_out"].map(player_map),
    "wicket_type": deliveries["wicket_type"],
})
deliveries_clean.to_csv("deliveries_clean.csv", index=False)
 
print("5 clean CSV files ban gayi: teams.csv, venues.csv, players.csv, matches_clean.csv, deliveries_clean.csv")