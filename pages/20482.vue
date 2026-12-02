<script setup lang="ts">
import { ref, onMounted, computed } from 'vue';

const fields = ref([
  0, 0, 0, 0,
  0, 0, 0, 0,
  0, 0, 0, 0,
  0, 0, 0, 0
]);

const fieldAnimation = ref(new Array(16).fill(false));
const newTileIndex = ref<number | null>(null);
const score = ref(0);
const bestScore = ref(0);
const currentTheme = ref<'classic' | 'pastel'>('classic');

// ---------- Themes ----------
const themes = {
  classic: {
    name: 'Classic',
    bg: '#faf8ef',
    text: '#776e65',
    boardBg: '#bbada0',
    emptyTile: '#cdc1b4',
    button: '#8f7a66',
    buttonHover: '#9f8b77',
    scoreBg: '#bbada0',
    scoreLabel: '#eee4da',
    scoreValue: '#ffffff',
    hint: '#bbada0',
    tiles: {
      0:    { bg: '#cdc1b4', color: 'transparent' },
      2:    { bg: '#eee4da', color: '#776e65' },
      4:    { bg: '#ede0c8', color: '#776e65' },
      8:    { bg: '#f2b179', color: '#f9f6f2' },
      16:   { bg: '#f59563', color: '#f9f6f2' },
      32:   { bg: '#f67c5f', color: '#f9f6f2' },
      64:   { bg: '#f65e3b', color: '#f9f6f2' },
      128:  { bg: '#edcf72', color: '#f9f6f2' },
      256:  { bg: '#edcc61', color: '#f9f6f2' },
      512:  { bg: '#edc850', color: '#f9f6f2' },
      1024: { bg: '#edc53f', color: '#f9f6f2' },
      2048: { bg: '#edc22e', color: '#f9f6f2' },
    } as Record<number, { bg: string; color: string }>
  },
  pastel: {
    name: 'Pastel',
    bg: '#faf5ff',                 // very soft lavender
    text: '#6b5b7a',
    boardBg: '#e9d5ff',            // soft purple
    emptyTile: '#f3e8ff',
    button: '#d8b4fe',             // light purple
    buttonHover: '#c084fc',
    scoreBg: '#f9a8d4',            // soft pink
    scoreLabel: '#ffffff',
    scoreValue: '#ffffff',
    hint: '#c4b5fd',
    tiles: {
      0:    { bg: '#f3e8ff', color: 'transparent' },
      2:    { bg: '#fce7f3', color: '#9d174d' },   // soft pink
      4:    { bg: '#fbcfe8', color: '#9d174d' },
      8:    { bg: '#f9a8d4', color: '#ffffff' },
      16:   { bg: '#f472b6', color: '#ffffff' },
      32:   { bg: '#e879f9', color: '#ffffff' },   // purple-pink
      64:   { bg: '#d946ef', color: '#ffffff' },
      128:  { bg: '#c084fc', color: '#ffffff' },   // purple
      256:  { bg: '#a855f7', color: '#ffffff' },
      512:  { bg: '#9333ea', color: '#ffffff' },
      1024: { bg: '#7e22ce', color: '#ffffff' },
      2048: { bg: '#6b21a8', color: '#ffffff' },
    } as Record<number, { bg: string; color: string }>
  }
};

const theme = computed(() => themes[currentTheme.value]);

// ---------- Lifecycle ----------
onMounted(() => {
  const savedTheme = localStorage.getItem('2048-theme') as 'classic' | 'pastel' | null;
  if (savedTheme && themes[savedTheme]) {
    currentTheme.value = savedTheme;
  }

  const savedBest = localStorage.getItem('2048-best');
  if (savedBest) bestScore.value = parseInt(savedBest);

  addNewField();
  addNewField();
  window.addEventListener('keydown', handleKeyDown);
});

// ---------- Game Logic (unchanged) ----------
const shuffle = (array: number[]) => array.sort(() => Math.random() - 0.5);

function getNewField() {
  return Math.random() > 0.1 ? 2 : 4;
}

function addNewField() {
  const indexes = shuffle(getAllIndexes(fields.value, 0));
  if (indexes.length > 0) {
    const idx = indexes[0];
    fields.value[idx] = getNewField();
    newTileIndex.value = idx;
    setTimeout(() => { newTileIndex.value = null; }, 300);
  }
}

function triggerAnimation(index: number) {
  fieldAnimation.value[index] = true;
  setTimeout(() => { fieldAnimation.value[index] = false; }, 200);
}

function getAllIndexes(arr: any[], val: any) {
  const indexes = [];
  let i = -1;
  while ((i = arr.indexOf(val, i + 1)) !== -1) indexes.push(i);
  return indexes;
}

function handleKeyDown(event: KeyboardEvent) {
  switch (event.key) {
    case 'ArrowUp': move('up'); break;
    case 'ArrowDown': move('down'); break;
    case 'ArrowLeft': move('left'); break;
    case 'ArrowRight': move('right'); break;
  }
}

function move(direction: string) {
  const previousFields = [...fields.value];
  let gained = 0;

  const processLine = (getIndexes: () => number[]) => {
    const values = getIndexes().map(i => fields.value[i]).filter(v => v !== 0);
    const { merged, points } = merge(values);
    gained += points;
    const indexes = getIndexes();
    indexes.forEach((idx, i) => {
      fields.value[idx] = merged[i] || 0;
      if (merged[i]) triggerAnimation(idx);
    });
  };

  if (direction === 'up') {
    for (let col = 0; col < 4; col++) {
      processLine(() => [0,1,2,3].map(row => row * 4 + col));
    }
  } else if (direction === 'down') {
    for (let col = 0; col < 4; col++) {
      processLine(() => [3,2,1,0].map(row => row * 4 + col));
    }
  } else if (direction === 'left') {
    for (let row = 0; row < 4; row++) {
      processLine(() => [0,1,2,3].map(col => row * 4 + col));
    }
  } else if (direction === 'right') {
    for (let row = 0; row < 4; row++) {
      processLine(() => [3,2,1,0].map(col => row * 4 + col));
    }
  }

  if (JSON.stringify(previousFields) !== JSON.stringify(fields.value)) {
    score.value += gained;
    if (score.value > bestScore.value) {
      bestScore.value = score.value;
      localStorage.setItem('2048-best', bestScore.value.toString());
    }
    addNewField();
  }
}

function merge(arr: number[]) {
  const merged: number[] = [];
  let points = 0;
  for (let i = 0; i < arr.length; i++) {
    if (arr[i] === arr[i + 1]) {
      const val = arr[i] * 2;
      merged.push(val);
      points += val;
      i++;
    } else {
      merged.push(arr[i]);
    }
  }
  return { merged, points };
}

function resetGame() {
  fields.value = Array(16).fill(0);
  score.value = 0;
  fieldAnimation.value = new Array(16).fill(false);
  addNewField();
  addNewField();
}

function setTheme(themeName: 'classic' | 'pastel') {
  currentTheme.value = themeName;
  localStorage.setItem('2048-theme', themeName);
}

function getTileStyle(value: number) {
  return theme.value.tiles[value] || { bg: '#3c3a32', color: '#f9f6f2' };
}

function getFontSize(value: number) {
  if (value >= 1000) return '1.6rem';
  if (value >= 100) return '1.9rem';
  return '2.2rem';
}
</script>

<template>
  <div class="game-wrapper" :style="{ backgroundColor: theme.bg, color: theme.text }">
    <!-- Header -->
    <header class="header">
      <div class="title-section">
        <h1 class="title">2048</h1>
        <p class="subtitle">Join the tiles, get to <strong>2048</strong>!</p>
      </div>

      <div class="scores">
        <div class="score-box" :style="{ backgroundColor: theme.scoreBg }">
          <span class="score-label" :style="{ color: theme.scoreLabel }">SCORE</span>
          <span class="score-value" :style="{ color: theme.scoreValue }">{{ score }}</span>
        </div>
        <div class="score-box" :style="{ backgroundColor: theme.scoreBg }">
          <span class="score-label" :style="{ color: theme.scoreLabel }">BEST</span>
          <span class="score-value" :style="{ color: theme.scoreValue }">{{ bestScore }}</span>
        </div>
      </div>
    </header>

    <!-- Controls + Theme Switcher -->
    <div class="controls">
      <NuxtLink to="/" class="back-link" :style="{ color: theme.text }">← Back</NuxtLink>

      <div class="theme-switcher">
        <button
            v-for="(t, key) in themes"
            :key="key"
            class="theme-btn"
            :class="{ active: currentTheme === key }"
            :style="{
            backgroundColor: currentTheme === key ? theme.button : 'transparent',
            color: currentTheme === key ? '#fff' : theme.text,
            borderColor: theme.button
          }"
            @click="setTheme(key as 'classic' | 'pastel')"
        >
          {{ t.name }}
        </button>
      </div>

      <button
          class="new-game-btn"
          :style="{ backgroundColor: theme.button }"
          @click="resetGame"
      >
        New Game
      </button>
    </div>

    <!-- Game Board -->
    <div class="board-container" :style="{ backgroundColor: theme.boardBg }">
      <div class="grid">
        <div
            v-for="(field, index) in fields"
            :key="index"
            class="tile"
            :class="{
            'tile-new': newTileIndex === index,
            'tile-merged': fieldAnimation[index]
          }"
            :style="{
            backgroundColor: getTileStyle(field).bg,
            color: getTileStyle(field).color,
            fontSize: getFontSize(field)
          }"
        >
          <span v-if="field !== 0">{{ field }}</span>
        </div>
      </div>
    </div>

    <p class="hint" :style="{ color: theme.hint }">
      Use arrow keys to move the tiles
    </p>
  </div>
</template>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Clear+Sans:wght@400;700&display=swap');

.game-wrapper {
  min-height: 90vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 24px 16px;
  font-family: 'Clear Sans', 'Helvetica Neue', Arial, sans-serif;
  transition: background-color 0.35s ease, color 0.35s ease;
}

/* Header */
.header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  width: 100%;
  max-width: 500px;
  margin-bottom: 16px;
}

.title {
  font-size: 4rem;
  font-weight: 700;
  margin: 0;
  line-height: 1;
}

.subtitle {
  margin: 4px 0 0;
  font-size: 0.95rem;
}

.scores {
  display: flex;
  gap: 8px;
}

.score-box {
  border-radius: 8px;
  padding: 8px 16px;
  min-width: 70px;
  text-align: center;
  display: flex;
  flex-direction: column;
  transition: background-color 0.3s ease;
}

.score-label {
  font-size: 0.7rem;
  font-weight: 700;
  letter-spacing: 0.5px;
}

.score-value {
  font-size: 1.4rem;
  font-weight: 700;
  line-height: 1.2;
}

/* Controls */
.controls {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
  max-width: 500px;
  margin-bottom: 20px;
  gap: 12px;
  flex-wrap: wrap;
}

.back-link {
  text-decoration: none;
  font-weight: 600;
  font-size: 0.95rem;
  transition: opacity 0.2s;
}

.back-link:hover {
  opacity: 0.75;
}

/* Theme Switcher */
.theme-switcher {
  display: flex;
  gap: 6px;
  background: rgba(0, 0, 0, 0.04);
  padding: 4px;
  border-radius: 10px;
}

.theme-btn {
  border: 2px solid;
  border-radius: 8px;
  padding: 6px 14px;
  font-size: 0.85rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s ease;
  background: transparent;
}

.theme-btn:hover {
  opacity: 0.9;
}

.theme-btn.active {
  box-shadow: 0 2px 6px rgba(0, 0, 0, 0.12);
}

/* New Game Button */
.new-game-btn {
  color: #ffffff;
  border: none;
  border-radius: 8px;
  padding: 10px 20px;
  font-size: 0.95rem;
  font-weight: 700;
  cursor: pointer;
  transition: background-color 0.2s, transform 0.1s;
}

.new-game-btn:hover {
  filter: brightness(1.08);
}

.new-game-btn:active {
  transform: scale(0.97);
}

/* Board */
.board-container {
  border-radius: 14px;
  padding: 12px;
  box-shadow: 0 6px 24px rgba(0, 0, 0, 0.1);
  transition: background-color 0.35s ease;
}

.grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  grid-template-rows: repeat(4, 1fr);
  gap: 12px;
  width: min(460px, 90vw);
  height: min(460px, 90vw);
}

/* Tiles */
.tile {
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  transition: transform 0.15s ease, background-color 0.25s ease, color 0.25s ease;
  user-select: none;
  position: relative;
}

.tile span {
  z-index: 1;
}

/* Animations */
.tile-new {
  animation: popIn 0.25s ease-out;
}

.tile-merged {
  animation: mergePulse 0.2s ease-out;
}

@keyframes popIn {
  0%   { transform: scale(0.4); opacity: 0.5; }
  70%  { transform: scale(1.08); }
  100% { transform: scale(1); opacity: 1; }
}

@keyframes mergePulse {
  0%   { transform: scale(1); }
  50%  { transform: scale(1.12); }
  100% { transform: scale(1); }
}

/* Hint */
.hint {
  margin-top: 24px;
  font-size: 0.9rem;
  text-align: center;
  transition: color 0.3s ease;
}

/* Responsive */
@media (max-width: 520px) {
  .title {
    font-size: 3rem;
  }

  .header {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }

  .scores {
    width: 100%;
    justify-content: flex-end;
  }

  .controls {
    justify-content: center;
  }
}
</style>