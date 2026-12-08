DATA_DIR = /home/lbonnet/data

all: data
	docker compose -f srcs/docker-compose.yml up -d build

data:
	mkdir -p $(DATA_DIR)/wordpress
	mkdir -p $(DATA_DIR)/mariadb

clean:
	docker compose -f srcs/docker-compose.yml down

fclean:
	docker compose -f srcs/docker-compose.yml down-v
	sudo rm -rf $(DATA_DIR)

re: fclean all

.PHONY: all data clean fclean re