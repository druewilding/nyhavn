# Nyhavn in pure CSS (well OK, SASS!)

## Install dependencies

    npm install

## Development

Start the sass watcher and local server together:

    npm run dev

Open web browser to http://localhost:7889/

### Compare with the photos

Add `?debug` to the address, http://localhost:7889/?debug, for a slider that fades between the CSS and the photos of the houses. `?debug=40` starts with the CSS at 40%.

## Production build

    npm run build

This puts the finished site in `dist`.

## Formatting

    npm run format

## Releases

Releases are made by release-please, and each one is put on GitHub Pages by the deploy-please workflow. The steps are shared: https://github.com/druewilding/workflows
