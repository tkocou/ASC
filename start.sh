#!/usr/bin/env bash
## The script is written for a Linux Mint / Ubuntu / Debian system
## feel free to alter it as you need to

#echo "This script is derived from a script written by ParisNeo"
#echo "It is used with the permission of ParisNeo (https://github.com/ParisNeo/lollms-webui)"

GET_PYTHON="python --version"
PYTHON_CMD=$(eval "$GET_PYTHON")
## returned text has uppercase letters, force a change to lowercase
PYTHON=$(echo "$PYTHON_CMD" | tr '[:upper:]' '[:lower:]')
ENV="-venv"
PYVENV=$PYTHON$ENV
BIT1=" is not installed. Would you like to install "
BIT2="? [Y/N] "
ENV_CHECK=" -m venv env"
ENV_CHECK_CMD=$PYTHON$ENV_CHECK
BUILD_ENV=" -m venv asc_env"
BUILD_ENV_CMD=$PYTHON$BUILD_ENV

if ping -q -c 1 google.com >/dev/null 2>&1; then
    echo -e "\e[32mInternet Connection working fine\e[0m"
    # Install git
    echo -n "Checking for Git..."
    if command -v git > /dev/null 2>&1; then
      echo "is installed"
    else
      read -p "Git is not installed. Would you like to install Git? [Y/N] " choice
      if [ "$choice" = "Y" ] || [ "$choice" = "y" ] ; then
        echo "Installing Git..."
        sudo apt update
        sudo apt install -y git
      else
        echo "Please install Git and try again."
        exit 1
      fi
    fi
    ## some other packages which should be installed
    #sudo apt update
    #sudo apt -y install python3 python-is-python3 python3-tk
    #pip install croniter pandas html5lib bs4 markdown tcl

    ## move to the $HOME directory
    cd ~

    # Check if git directory exists
    if [ -d ./ASC/.git ] ; then
        cd ./ASC
        echo Pulling latest changes
        git pull

    ## Check if we have an older ASC installation
    elif  [ -d ./ASC ] ; then
        echo Saving database and removing old installation
        cp ./ASC/asc.db .
        rm -rf ./ASC
        git clone https://github.com/tkocou/ASC ./ASC
        mv ./asc.db ./ASC
        cd ./ASC
        
    ## no ASC, then clone the repository
    else
        echo Cloning repository...
        git clone https://github.com/tkocou/ASC ./ASC
        cd ./ASC
    fi

     # Install Python and pip
    echo -n "Checking for "$PYTHON_CMD"..."
    if command -v $GET_PYTHON > /dev/null 2>&1; then
      echo "is installed"
    else
      ## bash is very picky about 'read', have to concantonate a prompt string.
      PROMPT=${PYTHON}${BIT1}${PYTHON}${BIT2}
      echo $PROMPT
      read choice
      if [ "$choice" = "Y" ] || [ "$choice" = "y" ]; then
        echo "Installing "$PYTHON_CMD"..."
        sudo apt update
        sudo apt install -y $PYTHON $PYVENV
      else
        echo "Please install "$PYTHON_CMD" and try again."
        exit 1
      fi
    fi

    # Install venv module
    echo -n "Checking for venv module..."
    if command -v $ENV_CHECK_CMD 2>&1; then
      echo "is installed"
    else
      PROMPT="venv module is not available. Would you like to install it? [Y/N] "
      echo $PROMPT
      read choice
      if [ "$choice" = "Y" ] || [ "$choice" = "y" ]; then
        echo "Installing venv module..."
        sudo apt update
        sudo apt install -y $PYVENV
      else
        echo "Please install venv module and try again."
        exit 1
      fi
    fi
# Create a new virtual environment
    echo -n "Creating virtual environment..."
    echo
    echo $BUILD_ENV_CMD
    echo
    RESULT=$(eval "$BUILD_ENV_CMD")
    echo $RESULT
    echo
    if [ $RESULT -ne 0 ]; then
      echo "Failed to create virtual environment. Please check your Python installation and try again."
      exit 1
    else
      echo "is created"
    fi
else
    echo -e "\e[32mMissing an Internet Connection\e[0m"
fi

# Activate the virtual environment
echo -n "Activating virtual environment..."
if source asc_env/bin/activate ; then
  echo "is active"
else
  echo "is not active. Use the 'bash' shell instead of 'sh'."
  exit 1
fi

# Install the required packages
echo "Installing requirements..."
## get the absolute path of the working directory
SCRIPT_DIR=$( cd -- "$( dirname -- '${BASH_SOURCE[0]}' )" & > /dev/null && pwd )
#HOME=eval ~
#BS4=$HOME/ASC/beautifulsoup4-4.12.2-py3-none-any.whl
BS4=$SCRIPT_DIR/beautifulsoup4-4.12.2-py3-none-any.whl
## Did we already download the file?
if [ -f $BS4 ] ; then
  echo "BS4 is present"
else
  wget  https://files.pythonhosted.org/packages/57/f4/a69c20ee4f660081a7dedb1ac57f29be9378e04edfcb90c526b923d4bebc/beautifulsoup4-4.12.2-py3-none-any.whl 
fi
## install other packages via pip
$PYTHON -m pip install pip --upgrade
$PYTHON -m pip install --upgrade -r ~/ASC/requirements.txt
$PYTHON -m pip install beautifulsoup4-4.12.2-py3-none-any.whl --upgrade 

## launcher needs update
if [ -f ~/bin/ASC-DB ] ;then
  rm ~/bin/ASC-DB
fi
## copy over this script and make it executable
cp $SCRIPT_DIR/start.sh ~/bin/ASC-DB
chmod +x ~/bin/ASC-DB

## Check if repository has already been cloned
## regardless if there is an Internet Connection
cd ~
if [ -f ~/ASC/ASC-DB.py ] ;then
    cd ~/ASC
    # Launch the Python application
    python ASC-DB.py &
fi

## The Linux desktop should now have a launcher installed
