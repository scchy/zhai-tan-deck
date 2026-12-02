/* 纸符志 combat HUD.
   Live play talks to Godot. preview.json is a still picture for the browser
   and is not a second rules engine. */

const LIVE = new URLSearchParams(location.search).get("live") === "1";

const turnEl = document.getElementById("turn");
const encounterEl = document.getElementById("encounter");
const enemyPortrait = document.querySelector(".fighter.enemy .portrait");
const rewardEl = document.getElementById("reward");
const offersEl = document.getElementById("offers");
const tickerEl = document.getElementById("ticker");
const previewNote = document.getElementById("preview-note");
const shaTrack = document.getElementById("sha-track");
const shaCaption = document.getElementById("sha-caption");
const playerName = document.getElementById("player-name");
const playerHp = document.getElementById("player-hp");
const playerHpFill = document.getElementById("player-hp-fill");
const playerBlock = document.getElementById("player-block");
const playerStatus = document.getElementById("player-status");
const papersEl = document.getElementById("papers");
const enemyName = document.getElementById("enemy-name");
const enemyHp = document.getElementById("enemy-hp");
const enemyHpFill = document.getElementById("enemy-hp-fill");
const enemyBlock = document.getElementById("enemy-block");
const enemyStatus = document.getElementById("enemy-status");
const intentIcon = document.getElementById("intent-icon");
const intentValue = document.getElementById("intent-value");
const yangBeads = document.getElementById("yang-beads");
const yangCaption = document.getElementById("yang-caption");
const drawCount = document.getElementById("draw-count");
const discardCount = document.getElementById("discard-count");
const handEl = document.getElementById("hand");
const endTurn = document.getElementById("end-turn");
const resultEl = document.getElementById("result");
const resultText = document.getElementById("result-text");
const restartBtn = document.getElementById("restart");

let lastRaw = "";
let latest = null;

function send(cmd) {
  const raw = JSON.stringify(cmd);
  if (window.ipc && typeof window.ipc.postMessage === "function") {
    window.ipc.postMessage(raw);
    return;
  }
  if (!LIVE) {
    return;
  }
  fetch("/action", {
    method: "POST",
    headers: { "Content-Type": "text/plain;charset=utf-8" },
    body: raw,
  }).then(function (resp) {
    return resp.text();
  }).then(applyRaw).catch(function () {});
}

function applyRaw(raw) {
  if (!raw || raw === lastRaw) {
    return;
  }
  lastRaw = raw;
  render(JSON.parse(raw));
}

function enemyArt(id) {
  if (id === "enemy_shigandang") {
    return "assets/shigandang.png";
  }
  return "assets/paper_doll.png";
}

function render(data) {
  latest = data;
  previewNote.hidden = !data.preview;
  turnEl.textContent = "第 " + data.turn + " 回合";
  if (encounterEl) {
    encounterEl.textContent = "第 " + (data.encounter || 1) + " 场";
  }
  if (enemyPortrait) {
    enemyPortrait.src = enemyArt(data.enemy && data.enemy.id);
  }
  const lines = (data.log || []).slice();
  lines.reverse();
  tickerEl.textContent = lines.join("\n");
  paintFighter(data.player || {}, playerName, playerHp, playerHpFill, playerBlock, playerStatus);
  const papers = data.player && data.player.papers ? data.player.papers : 0;
  const deity = data.player && data.player.deity ? "  已请" + data.player.deity : "";
  papersEl.textContent = "纸人 " + papers + deity;
  paintFighter(data.enemy || {}, enemyName, enemyHp, enemyHpFill, enemyBlock, enemyStatus);
  paintIntent(data.enemy || {});
  paintSha(data.player || {});
  paintYang(data.player || {});
  drawCount.textContent = "牌库 " + (data.drawCount || 0);
  discardCount.textContent = "弃牌 " + (data.discardCount || 0);
  paintHand(data.hand || []);
  endTurn.disabled = data.runPhase === "reward" || data.phase !== "player";
  paintOffers(data);
  if (data.runPhase === "done" && data.result === "victory") {
    resultEl.hidden = false;
    resultText.textContent = "这一路走完了\n你赢了";
  } else if (data.result === "victory" && data.runPhase !== "reward") {
    resultEl.hidden = false;
    resultText.textContent = "这一场赢了\n你赢了";
  } else if (data.result === "defeat") {
    resultEl.hidden = false;
    resultText.textContent = "阳气散尽\n你输了";
  } else {
    resultEl.hidden = true;
  }
}

function paintOffers(data) {
  if (!rewardEl || !offersEl) {
    return;
  }
  const showing = data.runPhase === "reward";
  rewardEl.hidden = !showing;
  offersEl.replaceChildren();
  if (!showing) {
    return;
  }
  (data.offers || []).forEach(function (card) {
    offersEl.appendChild(makeCard(card, function () {
      send({ cmd: "choose", index: card.index });
    }));
  });
}

function paintFighter(body, nameEl, hpEl, fillEl, blockEl, statusEl) {
  const maxHp = body.maxHp || 0;
  const hp = body.hp || 0;
  nameEl.textContent = body.name || "";
  hpEl.textContent = hp + "/" + maxHp;
  fillEl.style.width = maxHp > 0 ? (100 * hp / maxHp) + "%" : "0%";
  blockEl.textContent = "护体 " + (body.block || 0);
  const parts = [];
  (body.statuses || []).forEach(function (status) {
    parts.push(status.name + status.stacks);
  });
  statusEl.textContent = parts.join(" ");
}

function paintIntent(enemy) {
  const intent = enemy.intent || "attack";
  intentIcon.src = intent === "defend" ? "assets/intent-defend.svg" : "assets/intent-attack.svg";
  intentValue.textContent = String(enemy.intentValue || 0);
  intentValue.style.color = intent === "defend" ? "#246b40" : "#c73e32";
}

function paintSha(player) {
  const max = player.shaMax || 10;
  const value = player.sha || 0;
  shaCaption.textContent = player.shaCaption || ("煞气 " + value + "/" + max);
  shaTrack.replaceChildren();
  for (let mark = max; mark >= 1; mark -= 1) {
    const cell = document.createElement("div");
    cell.className = "sha-cell";
    if (mark <= value) {
      cell.classList.add("lit");
    }
    if (mark === 5 || mark === 8 || mark === 10) {
      cell.classList.add("mark");
    }
    shaTrack.appendChild(cell);
  }
}

function paintYang(player) {
  const max = player.yangMax || 0;
  const value = player.yang || 0;
  yangCaption.textContent = "阳气 " + value + "/" + max;
  yangBeads.replaceChildren();
  for (let i = 0; i < max; i += 1) {
    const bead = document.createElement("span");
    bead.className = "bead" + (i < value ? " on" : "");
    yangBeads.appendChild(bead);
  }
}

function paintHand(cards) {
  handEl.replaceChildren();
  const mid = (cards.length - 1) / 2;
  cards.forEach(function (card, i) {
    const rot = (i - mid) * 6;
    const button = makeCard(card, function () {
      send({ cmd: "play", index: card.index });
    });
    button.style.setProperty("--rot", rot + "deg");
    handEl.appendChild(button);
  });
}

function makeCard(card, onClick) {
  const button = document.createElement("button");
  button.type = "button";
  button.className = "card faction-" + (card.faction || "folk");
  if (!card.affordable) {
    button.classList.add("dim");
  }
  button.appendChild(gem(String(card.cost)));
  button.appendChild(line("sha-tag", card.sha || ""));
  button.appendChild(line("faction " + (card.faction || ""), card.factionName || ""));
  button.appendChild(line("name", card.name || ""));
  button.appendChild(line("rules", card.rules || ""));
  button.addEventListener("click", onClick);
  return button;
}

function gem(text) {
  const el = document.createElement("span");
  el.className = "gem";
  el.textContent = text;
  return el;
}

function line(className, text) {
  const el = document.createElement("span");
  el.className = className;
  el.textContent = text;
  return el;
}

endTurn.addEventListener("click", function () {
  send({ cmd: "end" });
});

restartBtn.addEventListener("click", function () {
  send({ cmd: "restart" });
});

window.addEventListener("keydown", function (event) {
  if (event.repeat) {
    return;
  }
  if (latest && latest.runPhase === "reward") {
    if (event.key === "r" || event.key === "R") {
      send({ cmd: "restart" });
    } else if (event.key >= "1" && event.key <= "3") {
      send({ cmd: "choose", index: Number(event.key) - 1 });
    }
    return;
  }
  if (event.key === " " || event.key === "Enter") {
    event.preventDefault();
    send({ cmd: "end" });
  } else if (event.key === "r" || event.key === "R") {
    send({ cmd: "restart" });
  } else if (event.key >= "1" && event.key <= "9") {
    send({ cmd: "play", index: Number(event.key) - 1 });
  }
});

document.addEventListener("message", function (event) {
  applyRaw(String(event.detail || ""));
});

function refresh() {
  return fetch("/state").then(function (resp) {
    return resp.text();
  }).then(applyRaw);
}

function boot() {
  if (LIVE) {
    refresh();
    window.setInterval(refresh, 250);
    return;
  }
  var still = "preview.json";
  var frame = new URLSearchParams(location.search).get("frame");
  if (frame === "reward") {
    still = "preview-reward.json";
  } else if (frame === "fight2") {
    still = "preview-fight2.json";
  }
  fetch(still).then(function (resp) {
    return resp.json();
  }).then(function (data) {
    data.preview = true;
    render(data);
    lastRaw = JSON.stringify(data);
  });
}

boot();
