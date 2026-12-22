// Filters the loan counts prepared by explorer_cells() in R/metrics.R.
{
  const { labels, cells, tiles } = JSON.parse(document.getElementById("explorer-data").textContent);
  const DIMENSIONS = ["period", "size", "sector", "state"];
  const EVERYTHING = { period: "All years", size: "All sizes", sector: "All industries", state: "All states" };
  const MIN_LOANS = 100;
  const el = id => document.getElementById(id);

  const chosen = { period: null, size: null, sector: null, state: null };   // position in labels, or null for all

  const percent = x => (x > 0 && x < 0.01 ? "<1%" : Math.round(x * 100) + "%");
  const dollars = x => {
    if (x >= 1e9) return "$" + (x / 1e9).toFixed(1) + "B";
    if (x >= 1e6) return "$" + (x / 1e6).toFixed(1) + "M";
    return x < 500 ? "$0" : "$" + Math.round(x / 1e3) + "K";
  };

  // Add up the loans that match the filters, split by one dimension.
  // That dimension's own filter is skipped, so its chart still shows the other choices.
  function totals(splitBy) {
    const groups = (splitBy ? labels[splitBy] : [0]).map(() => ({ loans: 0, failures: 0, lost: 0 }));
    const active = DIMENSIONS.filter(d => d !== splitBy && chosen[d] !== null);
    for (let i = 0; i < cells.loans.length; i++) {
      if (active.some(d => cells[d][i] !== chosen[d])) continue;
      const group = groups[splitBy ? cells[splitBy][i] : 0];
      group.loans += cells.loans[i];
      group.failures += cells.failures[i];
      group.lost += cells.written_off[i];
    }
    return groups;
  }

  const overall = totals(null)[0];
  const overallRate = overall.failures / overall.loans;

  // Pale pink to dark red, matching the heatmap: 0% to 50% failed
  function color(rate) {
    const stops = [[255, 238, 243], [229, 64, 122], [94, 10, 44]];
    const position = Math.min(rate / 0.5, 1) * 2;
    const from = Math.min(Math.floor(position), 1);
    return `rgb(${stops[from].map((c, k) => Math.round(c + (stops[from + 1][k] - c) * (position - from)))})`;
  }

  function choose(dimension, index) {
    chosen[dimension] = index;
    draw();
  }

  // One button per group, made once. Clicking it again clears that filter.
  function makeButtons(dimension, className) {
    return labels[dimension].map((label, i) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = className;
      button.addEventListener("click", () => choose(dimension, chosen[dimension] === i ? null : i));
      return button;
    });
  }

  const buttons = { state: makeButtons("state", "tile") };
  for (const tile of tiles) {
    const button = buttons.state[labels.state.indexOf(tile.state)];
    button.style.gridArea = `${tile.row} / ${tile.col}`;
    button.append(document.createElement("b"), document.createElement("span"));
    button.firstChild.textContent = tile.state;
    el("v-state").append(button);
  }
  for (const dimension of ["period", "size", "sector"]) {
    buttons[dimension] = makeButtons(dimension, "bar");
    buttons[dimension].forEach((button, i) => {
      for (const part of ["name", "track", "value"]) {
        button.append(Object.assign(document.createElement("span"), { className: part }));
      }
      button.children[0].textContent = labels[dimension][i];
      button.children[1].append(document.createElement("i"));
      el("v-" + dimension).append(button);
    });
  }

  for (const dimension of DIMENSIONS) {
    const select = el("f-" + dimension);
    select.add(new Option(EVERYTHING[dimension], ""));
    labels[dimension].forEach((label, i) => label !== "Unknown" && select.add(new Option(label, i)));
    select.addEventListener("change", () => choose(dimension, select.value === "" ? null : Number(select.value)));
  }

  function describe(loans, rate) {
    if (loans === 0) return "no loans match";
    if (DIMENSIONS.every(d => chosen[d] === null)) return "of loans failed";
    if (loans < MIN_LOANS) return "failed, but there are too few loans to read much into it";
    const gap = Math.round(rate * 100) - Math.round(overallRate * 100);
    if (gap === 0) return "failed, the same as all loans";
    const points = Math.abs(gap) === 1 ? "1 point" : `${Math.abs(gap)} points`;
    return `failed, ${points} ${gap > 0 ? "above" : "below"} all loans`;
  }

  function drawHeadline() {
    const { loans, failures, lost } = totals(null)[0];
    const rate = failures / loans;
    el("x-rate").textContent = loans ? percent(rate) : "None";
    el("x-compare").textContent = describe(loans, rate);
    el("x-loans").textContent = loans.toLocaleString("en-US");
    el("x-dollars").textContent = dollars(lost);
    el("x-average").textContent = failures ? dollars(lost / failures) : "None";
  }

  function rates(dimension) {
    return totals(dimension).map((g, i) => ({ ...g, i, rate: g.loans ? g.failures / g.loans : 0 }));
  }

  function drawGroups(dimension, groups, longestBar) {
    for (const { loans, rate, i } of groups) {
      const button = buttons[dimension][i];
      const enough = loans >= MIN_LOANS;
      button.setAttribute("aria-pressed", chosen[dimension] === i);
      button.classList.toggle("thin", !enough);
      button.title = `${labels[dimension][i]}: ${loans ? percent(rate) + " of " + loans.toLocaleString("en-US") + " loans failed" : "no loans"}`;
      if (dimension === "state") {
        if (button.children.length) button.children[1].textContent = enough ? percent(rate) : "";
        button.style.background = enough ? color(rate) : "";
        button.style.color = enough && rate > 0.21 ? "#fff" : "";
      } else {
        button.querySelector("i").style.width = enough ? (rate / longestBar) * 100 + "%" : "0";
        button.children[2].textContent = enough ? percent(rate) : "";
      }
    }
    if (dimension === "sector") {   // highest first, small groups last
      const order = g => (g.loans >= MIN_LOANS ? -g.rate : 1);
      groups.sort((a, b) => order(a) - order(b)).forEach((g, position) => (buttons.sector[g.i].style.order = position));
    }
  }

  function draw() {
    DIMENSIONS.forEach(d => (el("f-" + d).value = chosen[d] ?? ""));
    drawHeadline();
    const groups = DIMENSIONS.map(rates);
    // all bar charts share one scale, so lengths can be compared across them
    const longestBar = Math.max(0.4, ...groups.flat().filter(g => g.loans >= MIN_LOANS).map(g => g.rate));
    DIMENSIONS.forEach((dimension, k) => drawGroups(dimension, groups[k], longestBar));
  }

  function apply(filters) {
    DIMENSIONS.forEach(d => (chosen[d] = d in filters ? labels[d].indexOf(filters[d]) : null));
    draw();
  }
  document.querySelectorAll("[data-preset]").forEach(b => b.addEventListener("click", () => apply(JSON.parse(b.dataset.preset))));
  el("reset").addEventListener("click", () => apply({}));
  draw();
}
