#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

# Functions for menu selections pointing to respective service_id
WASH () {
  echo "Hairwash"
  QUERIED_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE name='Hairwash'")
}

CUT () {
  echo "Haircut"
  QUERIED_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE name='Haircut'")
}

COLOR () {
  echo "Haircoloring"
  QUERIED_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE name='Haircoloring'")
}

MASSAGE () {
  echo "Scalp Massage"
  QUERIED_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE name='Scalp Massage'")
}

EXIT () {
  echo -e "\nThank you for visitting us.\n"
}

# Check for client registration, if NOT found get name and ADD CLIENT IN REGISTRY 
CHECK_AND_GET_CLIENT_REGISTRATION () {
  
  # get client phone number
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  
  # get client id
  QUERIED_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  # if phone number NOT FOUND
  if [[ -z $QUERIED_ID ]]
  then

  # get client name
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  
  # insert both phone & name
  INSERT_DATA=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi
} 

# Retrieve desired appointment time, check availability and set appointment
SELECT_TIME () {
  # get client id, time, name and confirm service
  QUERIED_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  QUERIED_CLIENT_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id='$QUERIED_ID'")
  QUERIED_SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id='$QUERIED_SERVICE_ID'")
  echo -e "\nWhat time would you like your $QUERIED_SERVICE_NAME, $QUERIED_CLIENT_NAME?"
  read SERVICE_TIME
  
  # check availability
  AVAIL_CHECK=$($PSQL "SELECT COUNT(time) FROM appointments WHERE time='$SERVICE_TIME'")
  echo $AVAIL_CHECK
  
  # if no free appointments (only 2 at the same time), choose another time
  if [[ $AVAIL_CHECK -ge 2 ]]
  then
  echo -e "\nWe are all booked for this time. Please choose another time.\n"
  read SERVICE_TIME
  fi
}

# Confirm appointment
CONFIRM_APPOINTMENT () {
  # enter time into appointments
  INSERT_APPOINT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($QUERIED_ID, $QUERIED_SERVICE_ID, '$SERVICE_TIME')")
  
  # final confirmation sentence 
  echo -e "\nI have put you down for a $QUERIED_SERVICE_NAME at $SERVICE_TIME, $QUERIED_CLIENT_NAME.\n"
}

# salon name
echo -e "\n~~~~~ MY SALON ~~~~~\n"

# menu selection in while loop, so it restarts (with message) the menu display, if no correct selection has been made
while true;
do

# display welcome message and menu structure
echo "Welcome to My Salon, how can I help you?"
echo -e "\n1) Hairwash\n2) Haircut\n3) Haircoloring\n4) Scalp Massage\n5) Exit\n"
read SERVICE_ID_SELECTED

# code for service selection
case $SERVICE_ID_SELECTED in
1) WASH 
break ;;
2) CUT 
break ;;
3) COLOR
break ;;
4) MASSAGE
break ;;
5) EXIT
break ;;
*) echo -e "\nI could not find that service. What would you like today?\n" ;;

esac

done

# call the functions after menu display in correct order
CHECK_AND_GET_CLIENT_REGISTRATION
SELECT_TIME
CONFIRM_APPOINTMENT