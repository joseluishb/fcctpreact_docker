# Usar la imagen base oficial de PHP 8.3 con Apache
FROM php:8.3-apache

# Instalar dependencias y extensiones necesarias para Laravel
RUN apt-get update && apt-get install -y \
    git unzip zip curl ca-certificates libzip-dev libpng-dev libonig-dev libxml2-dev wget gnupg2 zsh \
    && docker-php-ext-install pdo pdo_mysql zip mbstring exif pcntl bcmath gd 

# Agregar Node.js 20.x y npm (desde Nodesource)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs

# Habilitar mod_rewrite de Apache (necesario para Laravel)
RUN a2enmod rewrite

# Establecer el directorio de trabajo en el contenedor
WORKDIR /var/www/html

# Copiar el código fuente de la aplicación al contenedor
COPY ./src /var/www/html

# Instalar dependencias de Composer (Laravel)
RUN curl -sS https://getcomposer.org/installer | php && \
    mv composer.phar /usr/local/bin/composer    

# Instalar Oh My Zsh y plugins útiles
RUN sh -c "$(wget https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -O -)" --unattended && \
    git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-/root/.oh-my-zsh/custom}/plugins/zsh-autosuggestions && \
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-/root/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting && \
    sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc && \
    echo "ZSH_THEME=\"agnoster\"" >> ~/.zshrc && \
    chsh -s $(which zsh)

# Configuración de Apache para apuntar a la carpeta public de Laravel
COPY ./apache/000-default.conf /etc/apache2/sites-available/000-default.conf

# Exponer el puerto 80 para el acceso web
EXPOSE 80

# Configurar el contenedor para iniciar Apache en primer plano
CMD ["apache2-foreground"]
