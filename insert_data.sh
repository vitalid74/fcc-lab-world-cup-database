#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$PSQL "TRUNCATE TABLE games, teams RESTART IDENTITY CASCADE;"

PRINT_OUT () {
  SELECT_ALL_RESULT=$($PSQL "SELECT * FROM games as g LEFT JOIN teams as w ON w.team_id = g.winner_id LEFT JOIN teams as o ON o.team_id = g.opponent_id;")
  if [[ -z $ELECT_ALL_RESULT ]]
  then
    echo -e "\nNothing found"
  else 
    echo $SELECT_ALL_RESULT
  fi

  SELECT_GAMES_RESULT=$($PSQL "SELECT * FROM games ORDER BY game_id;")
  if [[ -z $SELECT_GAMES_RESULT ]]
  then
    echo -e "\nGames nothing found"
  else 
    echo $SELECT_GAMES_RESULT
  fi

  SELECT_TEAMS_RESULT=$($PSQL "SELECT * FROM teams ORDER BY team_id;")
  if [[ -z $SELECT_TEAMS_RESULT ]]
  then
    echo -e "\nTeams nothing found"
  else 
    echo $SELECT_TEAMS_RESULT
  fi

}
# ------------------------------------------------------------------------------

# PRINT_OUT
# year,round,winner,opponent,winner_goals,opponent_goals
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WG OG
do 
  if [[ $YEAR != "year" ]]
  then
    echo "Record is : "$YEAR $ROUND $WINNER $LOSER $WG $OG

    # get winner_id
    echo -e "\tWinner is: $WINNER"
    W_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER';")
    if [[ -z $W_ID ]] 
    then 
      INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES ('$WINNER');")
      if [[ $INSERT_TEAM_RESULT = "INSERT 0 1" ]]
      then 
        W_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER';")
        echo -e "\tTeam $WINNER with ID $W_ID inserted" 
      fi
    fi
    echo -e "\tWinner ID is : $W_ID"

    # get opponent_id
    echo -e "\tOpponent is: $OPPONENT"
    O_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT';")
    if [[ -z $O_ID ]] 
    then 
      INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES ('$OPPONENT');")
      if [[ $INSERT_TEAM_RESULT = "INSERT 0 1" ]]
      then 
        O_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT';")
        echo -e "\tTeam $OPPONENT with ID $O_ID inserted" 
      fi
    fi
    echo -e "\tOpponent ID is : $O_ID"

    # insert game
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES ($YEAR, '$ROUND', $W_ID, $O_ID, $WG, $OG);")
    # echo $INSERT_GAME_RESULT
    if [[ $INSERT_GAME_RESULT = "INSERT 0 1" ]]
    then 
      echo "Game inserted"
    else 
      echo "Error inserting game"
    fi

  fi
done
# ------------------------------------------------------------------------------
# PRINT_OUT

