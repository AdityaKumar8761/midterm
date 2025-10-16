#!/bin/bash

red="\e[31m"
green="\e[32m"
yellow="\e[33m"
blue="\e[34m"
reset="\e[0m"

addusers() {
	echo "not done yeat"
}
           


setup_projects() {
    username="$1"
    count="$2"

    if [ -z "$username" ] || [ -z "$count" ]; then
        echo "Usage: ./sys_manager.sh setup_projects <username> <number_of_projects>"
        return
    fi

    home_dir="/home/$username"
    if [ ! -d "$home_dir" ]; then
        echo "Error: User '$username' does not exist or home directory not found."
        return
    fi

    proj_dir="$home_dir/projects"
    sudo mkdir -p "$proj_dir"

    for ((i=1; i<=count; i++)); do
        folder="$proj_dir/project$i"
        sudo mkdir -p "$folder"
        sudo bash -c "echo 'Project $i created for user $username on $(date)' > '$folder/README.txt'"
        sudo chown -R "$username":"$username" "$folder"
        sudo chmod 744 "$folder"
        sudo chmod 640 "$folder/README.txt"
    done

    echo "$count project folders created for user '$username'."
}







sys_report() {
    output_file="$1"

    if [ -z "$output_file" ]; then
        echo "Usage: ./sys_manager.sh sys_report <output_file>"
        return
    fi

    echo "Generating system report..."
    {
        echo "==== System Report ($(date)) ===="
        echo ""
        echo "Disk Usage:"
        df -h
        echo ""
        echo "Memory Info:"
        free -h
        echo ""
        echo "CPU Info:"
        lscpu | grep 'Model name\|CPU(s)\|Architecture'
        echo ""
        echo "Top 5 Memory-Consuming Processes:"
        ps -eo pid,comm,%mem --sort=-%mem | head -6
        echo ""
        echo "Top 5 CPU-Consuming Processes:"
        ps -eo pid,comm,%cpu --sort=-%cpu | head -6
    } > "$output_file"

    echo "Report saved to $output_file"
}






process_manage() {
    username="$1"
    action="$2"

    if [ -z "$username" ] || [ -z "$action" ]; then
        echo "Usage: ./sys_manager.sh process_manage <username> <action>"
        echo "Actions: list_zombies or list_stopped or kill_stopped"
        return
    fi

    case "$action" in
        list_zombies)
            ps -u "$username" -o pid,stat,comm | grep 'Z'
            ;;
        list_stopped)
            ps -u "$username" -o pid,stat,comm | grep 'T'
            ;;
        kill_zombies)
            echo " Zombie processes cannot be killed directly. They die when parent ends."
            ;;
        kill_stopped)
            echo "This operation needs root permission."
            sudo -v || { echo "Root access denied."; return; }
            ps -u "$username" -o pid,stat,comm | grep 'T' | awk '{print $1}' | xargs -r sudo kill -9
            echo "Stopped processes killed for user $username."
            ;;
        *)
            echo "Invalid action. Use: list_zombies | list_stopped | kill_zombies | kill_stopped"
            ;;
    esac
}




perm_owner() {
    echo "not done"
}





help_menu() {
echo -e "${green}This is my help desk${reset}"
echo -e "${yellow}for adding user${reset}"
echo -e "${red} use sudo here ${reset}"
echo "sudo ./sys_manager.sh add_users <usernames_file>"
echo ""
echo -e "${yellow}for setup project folders${reset}"  

echo "sudo ./sys_manager.sh setup_projects <username> <number_of_projects>"
echo ""
echo -e "${yellow} for sys monitoring report${reset}"
echo "./sys_manager.sh sys_report <output_file>"
echo ""
echo -e "${yellow}for Process management${reset}"
echo "./sys_manager.sh process_manage <username> <action>"
echo ""
echo -e "${yellow}for Permission and Ownership Mannager${reset}"
echo "./sys_manager.sh perm_owner <username> <path> <permissions> <owener> <group>"
echo ""

}


case "$1" in
    addusers) add_users "$2" ;;
    setup_projects) setup_projects "$2" "$3" ;;
    sys_report) sys_report "$2" ;;
    process_manage) process_manage "$2" "$3" ;;
    perm_owner) perm_owner "$2" "$3" "$4" "$5" "$6" ;;
    help|"") help_menu ;;
    *)
        echo "Invalid mode. Use './sys_manager.sh help' for available commands."
        ;;
esac
