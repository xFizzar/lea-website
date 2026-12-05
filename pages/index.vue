
<script setup lang="ts">
const links = [
  {
    title: '2048',
    description: 'Play the classic number puzzle game.',
    to: '/20482',
    icon: '🎮',
    color: 'purple'
  },
  {
    title: 'Lilies',
    description: 'A little collection of digital flowers.',
    to: '/LilyFlower',
    icon: '🌸',
    color: 'pink'
  },
  {
    title: 'Ascii Bouquet',
    description: 'A bouquet made entirely of ASCII art.',
    to: '/AsciiFlowerPage',
    icon: '💐',
    color: 'green'
  },
  {
    title: 'Simple Flower',
    description: 'A Flower made with Python Turtle converted to JS.',
    to: '/TurtleFlower',
    icon: '🌸',
    color: 'blue'
  },
  {
    title: 'Cosmic Galaxy',
    description: 'A Galaxy made with Python Turtle converted to JS.',
    to: '/TurtleGalaxy',
    icon: '🌌',
    color: 'purple'
  },
  {
    title: 'Sakura Tree',
    description: 'A tree made with CV2 converted to JS.',
    to: '/SakuraPage',
    icon: '🌸',
    color: 'pink'
  }
]
</script>

<template>
  <main class="homepage">
    <section class="hero">
      <span class="eyebrow">✦ MY DIGITAL SPACE</span>

      <h1>
        Welcome to my
        <span>little universe.</span>
      </h1>

      <p class="subtitle">
        A collection of projects, experiments and little things
        I've created. Take a look around!
      </p>
    </section>

    <section class="projects">
      <div class="section-heading">
        <h2>Explore</h2>
        <span>{{ links.length }} projects</span>
      </div>

      <div class="link-grid">
        <NuxtLink
            v-for="(link, index) in links"
            :key="link.to"
            :to="link.to"
            class="link-card"
            :class="`theme-${link.color}`"
        >
          <div class="card-top">
            <span class="card-icon">{{ link.icon }}</span>
            <span class="arrow">↗</span>
          </div>

          <div class="card-content">
            <span class="card-number">
              {{ String(index + 1).padStart(2, '0') }}
            </span>
            <h3>{{ link.title }}</h3>
            <p>{{ link.description }}</p>
          </div>
        </NuxtLink>
      </div>
    </section>

    <footer>
      Made with love <span>✦</span>
    </footer>
  </main>
</template>

<style scoped>
.homepage {
  min-height: 100vh;
  padding: 80px 24px 32px;
  background:
      radial-gradient(ellipse at 15% 10%, #eee8ff 0%, transparent 40%),
      radial-gradient(ellipse at 90% 30%, #ffeaf3 0%, transparent 35%),
      #faf9fc;
  color: #24202d;
  font-family: inherit;
}

.hero,
.projects {
  max-width: 1000px;
  margin: 0 auto;
}

.hero {
  padding: 65px 0 90px;
}

.eyebrow {
  display: inline-block;
  margin-bottom: 24px;
  padding: 9px 16px;
  border: 1px solid #e6def5;
  border-radius: 30px;
  color: #8565b5;
  background: #ffffffa8;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 2px;
}

h1 {
  max-width: 750px;
  margin: 0;
  font-size: clamp(42px, 7vw, 76px);
  line-height: 1.08;
  font-weight: 800;
  letter-spacing: -3px;
}

h1 span {
  display: block;
  background: linear-gradient(110deg, #9875d5, #e28eae);
  background-clip: text;
  -webkit-background-clip: text;
  color: transparent;
}

.subtitle {
  max-width: 470px;
  margin-top: 24px;
  color: #898391;
  font-size: 17px;
  line-height: 1.8;
}

.section-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 25px;
}

.section-heading h2 {
  font-size: 25px;
  font-weight: 750;
}

.section-heading span {
  color: #9992a2;
  font-size: 13px;
}

.link-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 20px;
}

.link-card {
  position: relative;
  display: flex;
  min-height: 225px;
  flex-direction: column;
  justify-content: space-between;
  padding: 26px;
  overflow: hidden;
  border: 1px solid #eeeaf2;
  border-radius: 22px;
  background: rgba(255, 255, 255, 0.85);
  color: #292431;
  text-decoration: none;
  box-shadow: 0 8px 30px rgba(50, 35, 75, 0.04);
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.link-card:hover {
  transform: translateY(-7px);
  box-shadow: 0 18px 40px rgba(50, 35, 75, 0.12);
}

.card-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.card-icon {
  display: grid;
  width: 55px;
  height: 55px;
  place-items: center;
  border-radius: 17px;
  font-size: 27px;
}

.arrow {
  color: #aaa2b2;
  font-size: 22px;
  transition: transform 0.25s;
}

.link-card:hover .arrow {
  transform: translate(4px, -4px);
}

.card-number {
  color: #aaa2b2;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 2px;
}

.card-content h3 {
  margin: 8px 0;
  font-size: 23px;
  font-weight: 750;
}

.card-content p {
  margin: 0;
  color: #928c9b;
  font-size: 13px;
  line-height: 1.6;
}

/* Individual card themes */
.theme-purple .card-icon {
  background: #f0e9ff;
}

.theme-pink .card-icon {
  background: #ffedf3;
}

.theme-green .card-icon {
  background: #e9f6ed;
}

.theme-blue .card-icon {
  background: #c5dcf8;
}

footer {
  max-width: 1000px;
  margin: 100px auto 0;
  padding-top: 25px;
  border-top: 1px solid #eeeaf2;
  color: #aaa3b1;
  text-align: center;
  font-size: 13px;
}

footer span {
  color: #d99ab9;
}

@media (max-width: 600px) {
  .homepage {
    padding: 35px 20px;
  }

  .hero {
    padding: 65px 0;
  }

  h1 {
    letter-spacing: -2px;
  }

  .link-grid {
    grid-template-columns: 1fr;
  }

  .link-card {
    min-height: 190px;
  }

  footer {
    margin-top: 65px;
  }
}
</style>
