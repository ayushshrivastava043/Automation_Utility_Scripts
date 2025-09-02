# Use an official miniconda3 as the base image
FROM continuumio/miniconda3@sha256:f3637fcc44fac7c20aebcc6fb8910cf76139ff2f4e6a7777d7643460bee50922 as builder

RUN apt-get update
RUN apt install python-dev default-libmysqlclient-dev --yes

# Set the working directory in the container
WORKDIR /app

# Copy only the env.yaml file into the container at /app
COPY env.yaml /app/

SHELL ["bash", "-c"]
# Create the environment:
RUN conda env create -f env.yaml --name app

# Initialize shell for conda
RUN echo "echo 'SOMETHING WILL HAPPEN'" >> ~/.bashrc
RUN echo ". /opt/conda/etc/profile.d/conda.sh" >> ~/.bashrc && \
    echo "conda activate app" >> ~/.bashrc

SHELL ["conda", "run", "-n", "app", "/bin/bash", "-c"]


RUN echo $0
RUN conda env list

RUN conda install conda-forge::poetry

RUN echo $0

# install approach 1
# for ubuntu (dev env):  sudo apt-get install python3-dev default-libmysqlclient-dev build-essential pkg-config
RUN apt-get install pkg-config --yes
RUN export MYSQLCLIENT_CFLAGS=$(mysql_config --cflags)
RUN export MYSQLCLIENT_LDFLAGS=$(mysql_config --libs)

RUN apt-get update && \
    apt-get install -y build-essential && \
    rm -rf /var/lib/apt/lists/*

COPY pyproject.toml poetry.lock ./
RUN poetry add mysqlclient==2.2.1

RUN poetry install --no-interaction --no-ansi --no-root --verbose
RUN poetry env info --path

RUN python -m spacy download en_core_web_sm

# Now copy the rest of the application into the container
RUN #prisma init
#COPY prisma /app/prisma
RUN #prisma generate
# RUN prisma migrate dev
COPY . /app/
RUN chmod +x /app/run.sh
# CMD ["/app/run.sh"]
#CMD ["python3", "app_runner.py"]


# ENTRYPOINT ["conda", "run", "--no-capture-output", "-n", "app", "python", "app_runner.py"]
# ENTRYPOINT ["conda", "run", "-n", "app", "bash", "./run.sh"]
#ENTRYPOINT ["conda", "run", "-n", "app", "python", "app_runner.py", "$RUN_CONFIG"]
#ENTRYPOINT ["conda", "run", "-n", "app", "python", "app_runner.py", "prod.yaml"]
#ENTRYPOINT ["conda", "run", "-n", "app", "python", "app_runner.py", "dev.yaml"]

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["python3", "app_runner.py", "prod.yaml"]  # Adjust the command as necessary

