#!/bin/env bash

function usage() {
	echo "usage: ./script.sh [flags]"
	echo "valid flags:"
	echo "	-r --reinstall	- reinstall backslash if found"
}

install=y

while test $# != 0
do
    case "$1" in
    --reinstall) reinstall=t ;;
    -r) reinstall=t ;;
    -n) install=0 ;;
	-p) no_project=1 ;;
    --) shift; break;;
    *)  usage ;;
    esac
    shift
done

function check_path() {
	path=$(echo "echo $PATH" | $SHELL)
	# echo "$path j"
	if [[ $path == *"backslash"* ]];then
		return 1
	fi;
	return 0
}

function add_to_path() {
	str='export "PATH=$PATH:$HOME/.backslash"'
	file_path="$HOME/.bashrc"
	if [[ $SHELL == *"zsh"* ]]; then file_path="$HOME/.zshrc";fi;
	confirm=y
	echo -n "add backslash to PATH in $file_path? [Y/n] "
	read confirm
	if [[ ! $confirm == *"n"* ]]; then
		contents=$(cat $file_path)
		echo -n "$contents
$str
" > $file_path
	fi
}

function add_backslash_script() {
	cp backslash.sh $HOME/.backslash/backslash
	chmod +x $HOME/.backslash/backslash
}

function install_modules() {
	pushd .
	cd ~/.backslash
	deno install
	# echo meow meow $PWD
	popd
}

if [ ! -e $HOME/.backslash/main.ts ] || [ reinstall ]; then
	if [ reinstall ] && [ -e $HOME/.backslash/main.ts ]; then
		echo -n "backslash found, delete? [Y/n] "
		confirm=y
		read confirm
		if [[ ! $confirm == *"n"* ]]; then
			echo "deleting"
			rm -rf $HOME/.backslash
		else
			install=n
		fi
	else
		echo "backslash not found, installing"
	fi
	if [ $install == "y" ]; then
		git clone https://github.com/WlodekM/scratch-text-coding-thingy.git ~/.backslash --recursive --depth 1
	fi
	if [ ! -e "$HOME/.backslash/backslash" ]; then
		add_backslash_script
	fi
	found=$(check_path)
	if [ ! $found ]; then
		add_to_path
	fi
	install_modules
fi

if [ $no_project ]; then exit 0; fi

echo -n "project name: "
read name

mkdir $name
cd $name

