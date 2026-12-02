<script setup lang="ts">

import {ref, onMounted} from 'vue';

let fields = ref([
  0, 0, 0, 0,
  0, 0, 0, 0,
  0, 0, 0, 0,
  0, 0, 0, 0
]);

let fieldAnimation = ref(new Array(16).fill(false));

const shuffle = (array: number[]) => {
  return array.sort(() => Math.random() - 0.5);
};

onMounted(() => {
  addNewField();
  addNewField();
  window.addEventListener('keydown', handleKeyDown);
});

function getNewField() {
  return Math.random() > 0.1 ? 2 : 4;
}

function addNewField() {
  let indexes = shuffle(getAllIndexes(fields.value, 0));
  if (indexes.length > 0) {
    fields.value[indexes[0]] = getNewField();
  }
}

function triggerAnimation(index: number) {
  fieldAnimation.value[index] = true;
  // Animation wieder zurücksetzen
  setTimeout(() => {
    fieldAnimation.value[index] = false;
  }, 300); // Dauer der Animation (300ms)
}

function getAllIndexes(arr: any[], val: any) {
  let indexes = [], i = -1;
  while ((i = arr.indexOf(val, i + 1)) != -1) {
    indexes.push(i);
  }
  return indexes;
}

function handleKeyDown(event: KeyboardEvent) {
  switch (event.key) {
    case 'ArrowUp':
      move('up');
      break;
    case 'ArrowDown':
      move('down');
      break;
    case 'ArrowLeft':
      move('left');
      break;
    case 'ArrowRight':
      move('right');
      break;
  }
}

function move(direction: string) {
  let moved = false;

  // Kopiere das aktuelle Feld, um Änderungen nachzuvollziehen
  let previousFields = [...fields.value];

  switch (direction) {
    case 'up':
      for (let col = 0; col < 4; col++) {
        let newCol = [];
        for (let row = 0; row < 4; row++) {
          if (fields.value[row * 4 + col] !== 0) {
            newCol.push(fields.value[row * 4 + col]);
          }
        }
        newCol = merge(newCol);
        for (let row = 0; row < 4; row++) {
          fields.value[row * 4 + col] = newCol[row] || 0;
          triggerAnimation(row * 4 + col);  // Animation auslösen
        }
      }
      break;
    case 'down':
      for (let col = 0; col < 4; col++) {
        let newCol = [];
        for (let row = 3; row >= 0; row--) {
          if (fields.value[row * 4 + col] !== 0) {
            newCol.push(fields.value[row * 4 + col]);
          }
        }
        newCol = merge(newCol);
        for (let row = 0; row < 4; row++) {
          fields.value[(3 - row) * 4 + col] = newCol[row] || 0;
          triggerAnimation(row * 4 + col);  // Animation auslösen
        }
      }
      break;
    case 'left':
      for (let row = 0; row < 4; row++) {
        let newRow = [];
        for (let col = 0; col < 4; col++) {
          if (fields.value[row * 4 + col] !== 0) {
            newRow.push(fields.value[row * 4 + col]);
          }
        }
        newRow = merge(newRow);
        for (let col = 0; col < 4; col++) {
          fields.value[row * 4 + col] = newRow[col] || 0;
          triggerAnimation(row * 4 + col);  // Animation auslösen
        }
      }
      break;
    case 'right':
      for (let row = 0; row < 4; row++) {
        let newRow = [];
        for (let col = 3; col >= 0; col--) {
          if (fields.value[row * 4 + col] !== 0) {
            newRow.push(fields.value[row * 4 + col]);
          }
        }
        newRow = merge(newRow);
        for (let col = 0; col < 4; col++) {
          fields.value[row * 4 + (3 - col)] = newRow[col] || 0;
          triggerAnimation(row * 4 + col);  // Animation auslösen
        }
      }
      break;
  }

  // Überprüfen, ob sich das Feld geändert hat
  if (JSON.stringify(previousFields) !== JSON.stringify(fields.value)) {
    addNewField();
  }

}

function merge(arr: number[]) {
  let merged = [];
  for (let i = 0; i < arr.length; i++) {
    if (arr[i] !== undefined) {
      if (arr[i] === arr[i + 1]) {
        merged.push(arr[i] * 2);
        i++;
      } else {
        merged.push(arr[i]);
      }
    }
  }
  return merged;
}

</script>

<template>
  <div id="top-left">
    <NuxtLink to="/">Back to Homepage</NuxtLink>
    <button @click="addNewField">Neues Feld hinzufügen</button>
  </div>

  <div id="container">
    <div id="grid">
      <NumberField
          class="number-field"
          :class="{ animate: fieldAnimation[index] }"
          v-for="(field, index) in fields"
          :key="index"
          :label="field"
          :display_number="field"
      />
    </div>
  </div>

</template>

<style scoped>

#top-left {
  position: absolute;
  top: 0;
  left: 0;
}

#container {
  height: 98vh;
  display: flex;
  align-items: center;
  justify-content: center;

  background: #faf8ef;
}

#grid {

  width: 500px;
  height: 500px;
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  grid-template-rows: repeat(4, 1fr);
  grid-column-gap: 10px;
  grid-row-gap: 10px;

  border: solid 5px gray;
  border-radius: 15px;
  padding: 20px;

  background-color: darkgray;
}

.number-field {
  display: flex;
  justify-content: center;
  align-items: center;
  font-size: 24px;
  font-weight: bold;
  transition: transform 0.3s ease, background-color 0.3s ease;
}

.animate {
  transform: scale(1.05);
}


</style>