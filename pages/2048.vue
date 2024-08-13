<script setup lang="ts">

let fields = ref([
  0, 0, 0, 0,
  1, 1, 0, 0,
  0, 0, 0, 0,
  0, 0, 0, 0
]);

const shuffle = (array: number[]) => {
  return array.sort(() => Math.random() - 0.5)
}

onMounted(() => {
  fields.value = shuffle(fields.value)
})

function getNewField() {
  return Math.random() > 0.1 ? 1 : 2;
}

function addNewField() {
  console.log("in function")
  let indexes = shuffle(getAllIndexes(fields.value, 0));
  console.log(indexes[0]);
  fields.value[indexes[0]] = getNewField();
}

function getAllIndexes(arr: any[], val: any) {
  let indexes = [], i = -1;
  while ((i = arr.indexOf(val, i+1)) != -1){
    indexes.push(i);
  }
  return indexes;
}

</script>

<template>
  <div id="top-left">
    <NuxtLink to="/">Back to Homepage</NuxtLink>
    <button @click="addNewField">TestAddField</button>
  </div>

  <div id="container">

    <div id="grid">
      <NumberField v-for="field in fields" :key="Math.random()" :label="field" :display_number="field"/>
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


</style>