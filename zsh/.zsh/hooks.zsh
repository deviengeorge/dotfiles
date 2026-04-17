# Auto-display PHP version on directory change
chpwd() {
    if [ -f .php-version ]; then
        echo "📦 Using PHP $(cat .php-version)"
    fi
}
