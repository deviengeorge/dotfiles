# Artisan shortcuts
alias artisan='php artisan'
alias tinker='php artisan tinker'
alias migrate='php artisan migrate'
alias migrate-fresh='php artisan migrate:fresh --seed'
alias migrate-rollback='php artisan migrate:rollback'
alias clear-cache='php artisan cache:clear && php artisan config:clear && php artisan route:clear && php artisan view:clear'

# Laravel on custom port
laravel-serve() {
    local port=${1:-8000}
    local version="${PHP_VERSION}"

    if [ -f .php-version ]; then
        version=$(cat .php-version | tr -d '[:space:]')
    fi

    echo "Starting Laravel on http://localhost:$port"
    docker run -it --rm -p $port:8000 -v $(pwd):/app -w /app devilbox/php-fpm:${version}-work php artisan serve --host=0.0.0.0 --port=8000 2>&1
}

# Create new Laravel project
laravel-new() {
    if [ -z "$1" ]; then
        echo "Usage: laravel-new <project-name> [php-version]"
        return
    fi

    local project=$1
    local version=${2:-8.2}

    docker run --rm -v $(pwd):/app -w /app devilbox/php-fpm:${version}-work composer create-project laravel/laravel $project
    cd $project
    echo "$version" > .php-version
    echo "✓ Created $project with PHP $version"
}

# Testing
alias pest='./vendor/bin/pest'
