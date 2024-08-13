<script setup lang="ts">

import EmptyField from "~/components/EmptyField.vue";

const props = defineProps<{
  display_number: number
}>();

const colors1: string[] = [
    // "#EEBAB7",
    "#E68A8D",
    "#C96068",
    "#AB4543",
    "#9B4443",

    // "#EEE1B7",
    "#E6CB8A",
    "#C9AF60",
    "#AB9943",
    "#9B8943",

    // "#EED3B7",
    "#E6B58A",
    "#C98860",
    "#AB7543",
    "#9B6B43",

    // "#E1E9B7",
    "#BDD299",
    "#7A9B57",
    "#5E7F19",
    "#466D1D",
]
const colors2: string[] = [
  // "#A8C7D6",
  "#84AABC",
  "#5C93AA",
  "#4B7A90",
  "#355C7D",

  // "#A8AFD6",
  "#848EBC",
  "#5C6BAA",
  "#4B5390",
  "#35387D",

  // "#BAA8D6",
  "#9B84BC",
  "#795CAA",
  "#6B4B90",
  "#57357D",

  // "#D4A8D6",
  "#BA84BC",
  "#A55CAA",
  "#8F4B90",
  "#7D3577",
]

// 2 4 8 16 32 64 128 256 512 1024 2048

let display : number = Math.pow(2, props.display_number)


</script>

<template>


  <div id="field" :style="{ backgroundColor: colors2.at(display_number) }" v-if="display_number !== 0">
    <span id="text">{{display}}</span>
  </div>
  <EmptyField v-else />

</template>

<style scoped>

* {
  font-family: monospace, serif;
}

  #field {
    width: 100%;
    height: 100%;
    border-radius: 15px;

    display: flex;
    align-items: center;
    justify-content: center;
  }

  #text {
    font-size: 2.5rem;
    font-weight: bold;
    user-select: none;
  }



</style>