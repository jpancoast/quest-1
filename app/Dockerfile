FROM dhi.io/node:26-alpine-dev

RUN mkdir -p /home/node/app/node_modules && chown -R node:node /home/node/app

WORKDIR /home/node/app

COPY package.json ./

COPY src/ /home/node/app/src/
COPY bin/ /home/node/app/bin/

USER node

RUN npm install

COPY --chown=node:node . .

EXPOSE 3000

CMD [ "node", "src/000.js" ]