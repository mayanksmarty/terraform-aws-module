version: 1
frontend:
  phases:
    preBuild:
      commands:
        - export NODE_OPTIONS=--max-old-space-size=16384
        - sudo dd if=/dev/zero of=swapfile bs=1K count=6M
        - sudo chmod 600 swapfile
        - sudo mkswap swapfile
        - sudo swapon swapfile
        - sudo swapon -s
        - yarn install
    build:
      commands:
        - yarn build
  artifacts:
    baseDirectory: build
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
