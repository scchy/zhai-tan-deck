/* 纸符志 combat HUD.
   Live play talks to Godot. preview.json is a still picture for the browser
   and is not a second rules engine. */

const LIVE = new URLSearchParams(location.search).get("live") === "1";

const turnEl = document.getElementById("turn");
const incenseEl = document.getElementById("incense");
const appEl = document.getElementById("app");
const roadEl = document.getElementById("road");
const roadNodes = document.getElementById("road-nodes");
const roadLines = document.getElementById("road-lines");
const shopEl = document.getElementById("shop");
const shopTitle = document.getElementById("shop-title");
const shopWares = document.getElementById("shop-wares");
const shopDeck = document.getElementById("shop-deck");
const shopRemove = document.getElementById("shop-remove");
const shopLeave = document.getElementById("shop-leave");
const eventEl = document.getElementById("event");
const eventTitle = document.getElementById("event-title");
const eventText = document.getElementById("event-text");
const eventChoices = document.getElementById("event-choices");
const roadHpEl = document.getElementById("road-hp");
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
let shopRemoving = false;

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
  if (id === "enemy_paper_horse") {
    return "assets/paper_horse.png";
  }
  if (id === "enemy_river_lamp") {
    return "assets/river_lamp.png";
  }
  if (id === "enemy_ferryman") {
    return "assets/ferryman.png";
  }
  if (id === "enemy_peddler") {
    return "assets/peddler.png";
  }
  if (id === "enemy_wusheng") {
    return "assets/wusheng.png";
  }
  if (id === "enemy_fisher") {
    return "assets/fisher.png";
  }
  if (id === "enemy_gonger") {
    return "assets/gonger.png";
  }
  if (id === "enemy_fishmonger") {
    return "assets/fishmonger.png";
  }
  return "assets/paper_doll.png";
}

function phaseOf(data) {
  return data.runPhase || "fight";
}

function render(data) {
  latest = data;
  const phase = phaseOf(data);
  if (phase !== "shop") {
    shopRemoving = false;
  }
  previewNote.hidden = !data.preview;
  if (appEl) {
    appEl.classList.toggle("mode-map", phase === "map" || phase === "done");
    appEl.classList.toggle("mode-shop", phase === "shop");
    appEl.classList.toggle("mode-event", phase === "event");
    appEl.classList.toggle("mode-fight", phase === "fight" || phase === "reward");
  }
  if (roadHpEl) {
    var showHp = phase === "map" || phase === "event" || phase === "shop" || phase === "done";
    roadHpEl.hidden = !showHp;
    roadHpEl.textContent = "气血 " + (data.playerHp || 0) + "/" + (data.playerMaxHp || 0);
  }
  if (incenseEl) {
    incenseEl.textContent = "香火 " + (data.incense || 0);
  }
  turnEl.textContent = phase === "fight" || phase === "reward" ? ("第 " + data.turn + " 回合") : (data.roadName || "");
  if (encounterEl) {
    encounterEl.textContent = phase === "fight" || phase === "reward"
      ? ("第 " + (data.encounter || 1) + " 场")
      : "";
  }
  paintRoad(data, phase);
  paintShop(data, phase);
  paintEvent(data, phase);
  if (enemyPortrait && data.enemy && data.enemy.id) {
    enemyPortrait.src = enemyArt(data.enemy.id);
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
  if (data.result === "victory") {
    resultEl.hidden = false;
    resultText.textContent = "出了这条巷\n你赢了";
  } else if (data.result === "defeat") {
    resultEl.hidden = false;
    resultText.textContent = "阳气散尽\n你输了";
  } else {
    resultEl.hidden = true;
  }
}

function nodeAnchor(node, maxCol) {
  var step = maxCol > 0 ? 78 / maxCol : 16;
  return {
    x: 6 + (node.column || 0) * step,
    y: 20 + (node.row || 0) * 24,
  };
}

function kindLabel(kind) {
  if (kind === "combat") {
    return "开战";
  }
  if (kind === "shop") {
    return "香烛";
  }
  if (kind === "event") {
    return "遇见";
  }
  if (kind === "end") {
    return "出巷";
  }
  return "巷口";
}

function paintRoad(data, phase) {
  if (!roadEl || !roadNodes || !roadLines) {
    return;
  }
  const showing = phase === "map" || phase === "done";
  roadEl.hidden = !showing;
  roadNodes.replaceChildren();
  roadLines.replaceChildren();
  if (!showing) {
    return;
  }
  const map = data.map || {};
  const nodes = map.nodes || [];
  var maxCol = 0;
  nodes.forEach(function (node) {
    if ((node.column || 0) > maxCol) {
      maxCol = node.column;
    }
  });
  const byId = {};
  nodes.forEach(function (node) {
    byId[node.id] = node;
    const spot = nodeAnchor(node, maxCol);
    const button = document.createElement("button");
    button.type = "button";
    button.className = "road-node state-" + (node.state || "locked");
    button.style.left = spot.x + "%";
    button.style.top = spot.y + "%";
    button.disabled = node.state !== "open";
    if (node.key) {
      button.appendChild(line("road-key", String(node.key)));
    }
    button.appendChild(line("road-kind", kindLabel(node.kind)));
    button.appendChild(line("road-name", node.name || ""));
    if (node.kind === "combat") {
      button.appendChild(line("road-detail", node.enemyName || ""));
      if (node.incense) {
        button.appendChild(line("road-detail", "+" + node.incense + " 香火"));
      }
    } else if (node.kind === "shop") {
      button.appendChild(line("road-detail", "请符"));
    } else if (node.kind === "event") {
      button.appendChild(line("road-detail", "有人招呼"));
    } else if (node.state === "current") {
      button.appendChild(line("road-detail", "你在这"));
    }
    if (node.state === "cleared") {
      button.appendChild(line("road-seal", "过"));
    }
    button.addEventListener("click", function () {
      if (node.state === "open") {
        send({ cmd: "travel", index: node.key - 1 });
      }
    });
    roadNodes.appendChild(button);
  });
  (map.edges || []).forEach(function (edge) {
    const from = byId[edge.from];
    const to = byId[edge.to];
    if (!from || !to) {
      return;
    }
    const a = nodeAnchor(from, maxCol);
    const b = nodeAnchor(to, maxCol);
    const x1 = a.x + 7;
    const y1 = a.y + 9;
    const x2 = b.x + 7;
    const y2 = b.y + 9;
    const bend = Math.max(y1, y2) + 10;
    const path = document.createElementNS("http://www.w3.org/2000/svg", "path");
    path.setAttribute("d", "M " + x1 + " " + y1 + " Q " + ((x1 + x2) / 2) + " " + bend + " " + x2 + " " + y2);
    roadLines.appendChild(path);
  });
}

function paintShop(data, phase) {
  if (!shopEl) {
    return;
  }
  const showing = phase === "shop";
  shopEl.hidden = !showing;
  if (!showing) {
    return;
  }
  const shop = data.shop || {};
  if (shopTitle) {
    shopTitle.textContent = shop.title || "香烛铺";
  }
  if (shopRemove) {
    shopRemove.textContent = shop.removed ? "已经抽走过" : ("抽走一张 · " + (shop.removeCost || 0) + " 香火");
    shopRemove.disabled = !!shop.removed;
  }
  if (shopWares) {
    shopWares.replaceChildren();
    (shop.wares || []).forEach(function (ware) {
      shopWares.appendChild(wareBlock(ware, ware.sold ? "已请" : (ware.price + " 香火"), function () {
        send({ cmd: "buy", index: ware.index });
      }));
    });
  }
  if (shopDeck) {
    shopDeck.hidden = !shopRemoving;
    shopDeck.replaceChildren();
    (shop.deck || []).forEach(function (card) {
      const label = (card.index < 9 ? (card.index + 1) + " " : "") + "抽走";
      shopDeck.appendChild(wareBlock(card, label, function () {
        send({ cmd: "remove", index: card.index });
      }));
    });
  }
}

function wareBlock(card, caption, onClick) {
  const wrap = document.createElement("div");
  wrap.className = "ware";
  wrap.appendChild(makeCard(card, onClick));
  wrap.appendChild(line("price", caption));
  return wrap;
}

function paintEvent(data, phase) {
  if (!eventEl) {
    return;
  }
  const showing = phase === "event";
  eventEl.hidden = !showing;
  if (!showing || !eventChoices) {
    return;
  }
  const scene = data.event || {};
  if (eventTitle) {
    eventTitle.textContent = scene.title || "";
  }
  if (eventText) {
    eventText.textContent = scene.text || "";
  }
  eventChoices.replaceChildren();
  (scene.choices || []).forEach(function (choice) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "event-choice";
    if (!choice.affordable) {
      button.classList.add("dim");
    }
    button.appendChild(line("road-key", String(choice.index + 1)));
    button.appendChild(line("name", choice.label || ""));
    button.appendChild(line("rules", choice.text || ""));
    button.addEventListener("click", function () {
      send({ cmd: "pick", index: choice.index });
    });
    eventChoices.appendChild(button);
  });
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

if (shopRemove) {
  shopRemove.addEventListener("click", function () {
    shopRemoving = !shopRemoving;
    if (latest) {
      paintShop(latest, phaseOf(latest));
    }
  });
}

if (shopLeave) {
  shopLeave.addEventListener("click", function () {
    send({ cmd: "leave" });
  });
}

window.addEventListener("keydown", function (event) {
  if (event.repeat || !latest) {
    return;
  }
  const phase = phaseOf(latest);
  if (event.key === "r" || event.key === "R") {
    send({ cmd: "restart" });
    return;
  }
  if (phase === "map") {
    if (event.key >= "1" && event.key <= "9") {
      send({ cmd: "travel", index: Number(event.key) - 1 });
    }
    return;
  }
  if (phase === "event") {
    if (event.key >= "1" && event.key <= "3") {
      send({ cmd: "pick", index: Number(event.key) - 1 });
    }
    return;
  }
  if (phase === "shop") {
    if (event.key === "x" || event.key === "X") {
      shopRemoving = !shopRemoving;
      paintShop(latest, phase);
      return;
    }
    if (event.key === " " || event.key === "Enter") {
      event.preventDefault();
      send({ cmd: "leave" });
      return;
    }
    if (shopRemoving && event.key >= "1" && event.key <= "9") {
      send({ cmd: "remove", index: Number(event.key) - 1 });
      return;
    }
    if (!shopRemoving && event.key >= "1" && event.key <= "3") {
      send({ cmd: "buy", index: Number(event.key) - 1 });
    }
    return;
  }
  if (phase === "reward") {
    if (event.key >= "1" && event.key <= "3") {
      send({ cmd: "choose", index: Number(event.key) - 1 });
    }
    return;
  }
  if (phase === "done") {
    return;
  }
  if (event.key === " " || event.key === "Enter") {
    event.preventDefault();
    send({ cmd: "end" });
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
  } else if (frame === "map") {
    still = "preview-map.json";
  } else if (frame === "shop") {
    still = "preview-shop.json";
  } else if (frame === "lane") {
    still = "preview-lane.json";
  } else if (frame === "event") {
    still = "preview-event.json";
  } else if (frame === "river") {
    still = "preview-river.json";
  } else if (frame === "ferry") {
    still = "preview-ferry.json";
  } else if (frame === "story") {
    still = "preview-story.json";
  } else if (frame === "stage") {
    still = "preview-stage.json";
  } else if (frame === "nets") {
    still = "preview-nets.json";
  } else if (frame === "drums") {
    still = "preview-drums.json";
  } else if (frame === "fish") {
    still = "preview-fish.json";
  } else if (frame === "exit") {
    still = "preview-exit.json";
  } else if (frame === "willow") {
    still = "preview-willow.json";
  } else if (frame === "sill") {
    still = "preview-sill.json";
  } else if (frame === "lantern") {
    still = "preview-lantern.json";
  } else if (frame === "hearth") {
    still = "preview-hearth.json";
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
