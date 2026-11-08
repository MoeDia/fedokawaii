"use strict";
// A tiny catch game: dots fall, the paddle follows the pointer, a caught dot scores.
const canvas = document.getElementById("game");
const ctx = canvas.getContext("2d");
const colour = (name) => getComputedStyle(document.documentElement).getPropertyValue(name).trim();
let paddle = canvas.width / 2;
let score = 0;
const dots = [];

function move(event) {
  const box = canvas.getBoundingClientRect();
  paddle = ((event.clientX - box.left) / box.width) * canvas.width;
}
canvas.addEventListener("pointermove", move);
canvas.addEventListener("pointerdown", move);

function step() {
  if (Math.random() < 0.04) dots.push({ x: Math.random() * canvas.width, y: 0 });
  for (const dot of dots) dot.y += 1.5;
  for (let i = dots.length - 1; i >= 0; i--) {
    const dot = dots[i];
    if (dot.y >= canvas.height - 6 && Math.abs(dot.x - paddle) < 16) { score++; dots.splice(i, 1); }
    else if (dot.y > canvas.height) dots.splice(i, 1);
  }
}

function draw() {
  ctx.fillStyle = colour("--bg");
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.fillStyle = colour("--accent");
  for (const dot of dots) ctx.fillRect(Math.round(dot.x), Math.round(dot.y), 4, 4);
  ctx.fillStyle = colour("--fg");
  ctx.fillRect(Math.round(paddle - 16), canvas.height - 4, 32, 4);
  ctx.fillText("score " + score, 4, 10);
}

function frame() { step(); draw(); requestAnimationFrame(frame); }
if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) requestAnimationFrame(frame);
else draw();
