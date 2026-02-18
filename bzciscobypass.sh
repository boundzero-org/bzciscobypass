#!/bin/bash

### BoundZero Cisco Bypasser
### Developed by HustenCodes

TEST_DNS="1.1.1.1"

is_valid_yn () {
    if is_yes "$1" || is_no "$1"; then
        true
        return
    fi

    false
}

is_yes () {
    if [[ "$1" =~ ^(yes|y)$ ]]; then
        true
        return
    fi

    false
}

is_no () {
    if [[ "$1" =~ ^(no|n)$ ]]; then
        true
        return
    fi

    false
}

echo "BoundZero Cisco Bypasser"
echo

# sudo check
if ! [[ -w /etc/hosts ]] || ! [[ -r /etc/hosts ]]; then
    echo "Could not read and write to '/etc/hosts'!" >&2
    echo "(Try running 'sudo ./$(basename "$0")' instead)"
    echo
    exit 1
fi

while true; do
    echo
    
    # User input
    read -rp "Enter a URL to generate a bypass for ('q' to quit): " url
    if [[ $url == 'q' ]]; then
        break
    fi

    # Get url's raw ip address
    ip=$(dig +short "$url" @"$TEST_DNS" | head -n 1)
    if [[ $ip == "" ]]; then
        echo "Could not get IP for '$url'!"
        echo "Please check your spelling and try again!"
        continue
    fi

    new_entry="$ip $url"

    # Add note to hosts if not already created
    if ! grep "created by Boundzero" /etc/hosts >/dev/null; then
        echo -e "\n\n# The following was created by Boundzero Cisco Bypasser" >> /etc/hosts 
    fi

    # Handle pre-existing entry
    old_entry=$(grep "$url" /etc/hosts | head -n 1)
    if [[ $old_entry != "" ]]; then
        echo "Entry for '$url' already has a bypass!"
        read -rp "Do you want to replace it? [Y/n] " overwrite
        
        while ! is_valid_yn "$overwrite" || [[ "$overwrite" =~ ^(|q)$ ]]; do
            echo
            echo "Invalid response '$overwrite' please input either yes/y, no/n or q!"
            read -rp "Do you want to replace it? [Y/n] " overwrite
        done

        # Quit option
        if [[ $overwrite == "q" ]]; then
            break
        fi

        # 'No' skip
        if is_no "$overwrite"; then
            continues
        fi
        
        sed "s/$old_entry/$new_entry/g" /etc/hosts >/dev/null
        echo "Successfully overwrote entry for '$url' (generated ip: \`$ip\`)"
    else
        echo -e "\n$new_entry" >> /etc/hosts 
        echo "Successfully added bypass to '$url' (generated ip: \`$ip\`)"
    fi
done