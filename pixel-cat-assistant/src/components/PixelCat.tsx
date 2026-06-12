import React from 'react';

const sprites = {
  idle: [
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wbbbbbbbbbw",
    ".....wbweebweebw",
    "..ww.wbbbbbbbbbw",
    ".wbww.wwwwwwww..",
    ".wbwbbbbbbbbbw..",
    "..wbbbbbbbbbbbw.",
    "...wwwwwwwwwwww.",
    "....w.w....w.w..",
    "....www....www.."
  ],
  walk1: [
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wbbbbbbbbbw",
    ".....wbweebweebw",
    "..ww.wbbbbbbbbbw",
    ".wbww.wwwwwwww..",
    ".wbwbbbbbbbbbw..",
    "..wbbbbbbbbbbbw.",
    "...wwwwwwwwwwww.",
    ".....ww.....ww..",
    ".....ww.....ww.."
  ],
  walk2: [
    "........ww...ww.",
    ".......wbww.wbww",
    "......wbbbbwbbbw",
    "......wbbbbbbbbw",
    "......wbweebweew",
    "...ww.wbbbbbbbbw",
    "..wbww.wwwwwwww.",
    "..wbwbbbbbbbbbw.",
    "...wbbbbbbbbbbbw",
    "....wwwwwwwwwwww",
    ".....w.w....w.w.",
    ".....w.w....w.w."
  ],
  stretch: [
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wbwpbwwbbbw", 
    "..ww.wbbbbbbbbbw",
    ".wbww.wwwwwwww..",
    ".wbwbbbbbbbbbw..",
    "..wwbbbbbbbbbbw.",
    "...wwwwwwwwwwww.",
    "....w.w....w.w..",
    "....w.w....w.w..",
    "................"
  ],
  sleep1: [
    "................",
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wbwwbwwbbbw",
    "wwww.wbbbbbbbbbw",
    "wbbbwwwwwwwwww..",
    ".wbbbbbbbbbbbbw.",
    "..wwwwwwwwwwwww.",
    "................"
  ],
  sleep2: [
    "................",
    "................",
    "................",
    "........ww...ww.",
    ".......wbww.wbww",
    "......wbbbbwbbbw",
    "......wbwwbwwbbw",
    "wwww..wbbbbbbbbw",
    "wbbbw..wwwwwwww.",
    ".wbbbbbbbbbbbbw.",
    "..wwwwwwwwwwwww.",
    "................"
  ],
  melt1: [ // alias for melt
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wweewweewbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt2: [ // melt blink
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wwwwwwwwwbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt3: [ // melt tail wag
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wweewweewbw",
    "....wbbbbbbbbbbww.",
    "...wbbbbbbbbbbbbww",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt_sleep: [
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wwwwwwwwwbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt_sleep_breathe: [
    "................",
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wwwwwwwwwbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt_sleep_tail: [
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wwwwwwwwwbw",
    "....wbbbbbbbbbbww.",
    "...wbbbbbbbbbbbbww",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt_eyes: [
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wweewweewbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  melt_eyes_breathe: [
    "................",
    "................",
    "................",
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wweewweewbw",
    "....wbbbbbbbbbbw",
    "...wbbbbbbbbbbbbw",
    "..wbbbbbbbbbbbbbbw",
    ".wwwwwwwwwwwwwwwwww",
    ".wwwwwwwwwwwwwwwww.",
    "..................."
  ],
  idle_blink: [
    ".......ww...ww..",
    "......wbww.wbww.",
    ".....wbbbbwbbbbw",
    ".....wbbbbbbbbbw",
    ".....wbwwwwwwbbw",
    "..ww.wbbbbbbbbbw",
    ".wbww.wwwwwwww..",
    ".wbwbbbbbbbbbw..",
    "..wbbbbbbbbbbbw.",
    "...wwwwwwwwwwww.",
    "....w.w....w.w..",
    "....www....www.."
  ]
};

const colorMap: Record<string, string> = {
  '.': 'transparent',
  'b': '#171717', // neutral-900
  'w': '#000000', // black
  'e': '#0ea5e9', // sky-500 blue eyes
  'h': '#f472b6', // pink-400 hover eyes
  'p': '#f472b6', // pink-400 (mouth/nose)
};

export type CatState = 'idle' | 'walk1' | 'walk2' | 'stretch' | 'sleep1' | 'sleep2' | 'melt' | 'melt1' | 'melt2' | 'melt3' | 'idle_blink' | 'melt_sleep' | 'melt_sleep_breathe' | 'melt_sleep_tail' | 'melt_eyes' | 'melt_eyes_breathe';

interface PixelCatProps {
  state: CatState;
  facing: 'left' | 'right';
  scale?: number;
  hovered?: boolean;
  skin?: string;
}

export function PixelCat({ state, facing, scale = 4, hovered = false, skin = 'black' }: PixelCatProps) {
  const sprite = sprites[state] || sprites.idle;

  const getColor = (char: string, x: number, y: number) => {
    if (char === '.') return 'transparent';
    if (char === 'p') return '#f472b6'; // pink nose/mouth

    // Hover eye override
    const getHoverColor = () => {
      if (skin === 'white') return '#3b82f6'; // blue
      if (skin === 'orange') return '#22c55e'; // green
      if (skin === 'grey') return '#f472b6'; // pink
      if (skin === 'cow') return '#f472b6'; // pink
      return colorMap['h']; // default pink
    };

    if ((char === 'e' || char === 'c') && hovered) return getHoverColor();

    if (skin === 'white') {
        if (char === 'b') return '#ffffff';
        if (char === 'w') return '#000000'; // black outline
        if (char === 'e') return '#000000'; // black eyes default
    } else if (skin === 'orange') {
        if (char === 'b') return '#fb923c';
        if (char === 'w') return '#c2410c';
        if (char === 'e') return '#78350f'; // brown eyes default
    } else if (skin === 'grey') {
        if (char === 'b') return '#9ca3af'; // gray base
        if (char === 'w') return '#4b5563'; // gray outline
        if (char === 'e') return '#3b82f6'; // blue eyes default
    } else if (skin === 'cow') {
        // Cow patch logic: blockier noise
        const px = Math.floor(x / 4);
        const py = Math.floor(y / 4);
        const patch = (Math.sin(px * 12.9898 + py * 78.233) * 43758.5453) % 1 > 0.5;
        let isWhiteSpot = patch;
        // manually add a white spot on the body
        if (y === 7 && x >= 5 && x <= 8) isWhiteSpot = true;
        if (y === 8 && x >= 5 && x <= 9) isWhiteSpot = true;
        if (char === 'b') return isWhiteSpot ? '#ffffff' : '#171717'; // white spots, black base
        if (char === 'w') return '#000000';
        if (char === 'e') return '#eab308'; // yellow eyes
    }

    // Default black
    return colorMap[char] || 'transparent';
  };

  return (
    <div 
      className="flex flex-col select-none pointer-events-none"
      style={{
        transform: `scaleX(${facing === 'left' ? -1 : 1})`
      }}
    >
      {sprite.map((row, y) => (
        <div key={y} className="flex">
           {row.split('').map((char, x) => (
            <div 
              key={`${x}-${y}`} 
              style={{
                width: scale,
                height: scale,
                backgroundColor: getColor(char, x, y)
              }}
            />
          ))}
        </div>
      ))}
    </div>
  );
}
