function getRGB() {
    c=$(niri msg pick-color | grep -Po 'rgb(.*)'); 
    if [[ -z "$c" ]]; then
        return 1
    fi 
    wl-copy "$c"
    notify-send '已复制颜色' "$c" 
}

function getHex() {
    c=$(niri msg pick-color | grep -Po '#.*'); 
    if [[ -z "$c" ]]; then
        return 1
    fi 
    wl-copy "$c"
    notify-send '已复制颜色' "$c" 
}

function getAll() {
    c=$(niri msg pick-color); 
    if [[ -z "$c" ]]; then
        return 1
    fi 
    wl-copy "$c"
    notify-send '已复制颜色' "$c" 
}


function main() {
    echo "\$#=$#" "\$1=$1"
    if [[ "$#" == "1" && "$1" == "-l" ]]; then
        getRGB 
    elif [[ "$#" == "1" && "$1" == "-r" ]]; then
        getHex 
    elif [[ "$#" == "1" && "$1" == "-m" ]]; then
        getAll
    else
        return 1
    fi

    return 0
}

main "$@"
