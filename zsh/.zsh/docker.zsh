# MySQL
alias mysql-start='docker run -d --name mysql --network host -e MYSQL_ROOT_PASSWORD=root -e MYSQL_USER=user -e MYSQL_PASSWORD=password -e MYSQL_DATABASE=laravel -p 3306:3306 mysql:8.0'
alias mysql-stop='docker stop mysql && docker rm mysql'
alias mysql-restart='mysql-stop && mysql-start'

# PostgreSQL
alias pgsql-start='docker run -d --name postgres -e POSTGRES_PASSWORD=secret -e POSTGRES_DB=laravel -p 5432:5432 postgres:15'
alias pgsql-stop='docker stop postgres && docker rm postgres'

# Redis
alias redis-start='docker run -d --name redis -p 6379:6379 redis:alpine'
alias redis-stop='docker stop redis && docker rm redis'

# Docker cleanup
alias docker-clean='docker system prune -af'
alias docker-stop-all='docker stop $(docker ps -q)'
