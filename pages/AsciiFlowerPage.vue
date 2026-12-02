<script setup lang="ts">

import AsciiFlower from "~/components/AsciiFlower.vue";
</script>

<template>
  <div id="top-left">
    <NuxtLink to="/">Back to Homepage</NuxtLink>
  </div>
  <main>

    <AsciiFlower/>
  </main>

</template>

<style scoped>

#top-left {
  position: relative;
  top: 0;
  left: 0;
}

</style>