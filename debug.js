// Compare the houses with their photos: open the page with ?debug and drag the slider.
// ?debug=40 starts with the CSS at 40%. Without ?debug, nothing here runs.
(() => {
  const url = new URL(window.location.href);
  if (!url.searchParams.has("debug")) return;

  const start = url.searchParams.get("debug");
  const panel = document.createElement("label");
  panel.className = "debug-panel";
  panel.innerHTML = `Photo <input type="range" min="0" max="100" /> CSS <output></output>`;
  const slider = panel.querySelector("input");
  const output = panel.querySelector("output");
  slider.value = start === "" || Number.isNaN(Number(start)) ? 50 : start;

  // The photo goes on top and fades out, which looks the same as fading the CSS in front
  // of it, but keeps the layers of the houses in the right order
  const photos = [...document.querySelectorAll(".house")].map((house) => {
    const photo = document.createElement("img");
    photo.className = "debug-photo";
    photo.src = `images/${house.id}.png`;
    photo.alt = "";
    house.append(photo);
    return photo;
  });

  const update = () => {
    output.textContent = `${slider.value}%`;
    for (const photo of photos) photo.style.opacity = 1 - slider.value / 100;
  };

  slider.addEventListener("input", update);
  // Remember the position in the address, so that it is kept when the page is reloaded
  slider.addEventListener("change", () => {
    url.searchParams.set("debug", slider.value);
    window.history.replaceState(null, "", url);
  });

  document.body.append(panel);
  update();
})();
