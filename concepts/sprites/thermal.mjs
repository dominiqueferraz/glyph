// One 144-unit drawing per material. Keep the growth rings, weave, petal
// positions and mineral seams recognizable as their contours change.
export function thermal({index, pick, path, dot, group, change, tile, grain, bands, art, recolor}) {
  const coal='39272a', scar='9e351e', red='e54913', gold='ff9b16', light='ffe382'
  const indigo='336180', blue='488cb3', sky='87cde4', white='efffff'
  const flecks=(pts)=>pts.map(([x,y,r],i)=>dot(i%2?red:gold,x,y,r)).join('')
  const ember=pick(
    // Inner turn of the spiral catches first, curling up the right edge.
    path(red,'M12 90Q14 71 7 55Q25 69 27 90ZM0 39C35 -7 112 -8 130 47Q123 39 113 38Q128 55 118 73C121 12 44 3 0 59ZM0 94Q11 130 49 144H17L0 127Z')+
    path(red,'M15 105Q1 88 7 55Q12 69 17 70C23 29 83 9 101 53C116 97 57 113 52 76Q52 62 67 62C52 87 92 92 89 61C79 26 20 51 32 90C47 133 115 104 109 66L117 80Q131 64 125 27C151 79 131 129 77 133Q89 126 88 121Q29 146 15 105Z')+
    path(gold,'M21 75C24 25 104 16 100 70C97 97 61 104 56 79C72 98 100 73 87 55C73 34 37 43 21 75ZM14 77C31 135 109 121 119 74Q124 82 121 92Q134 82 134 58C148 97 103 124 62 124C39 124 16 109 14 77Z')+
    path(light,'M30 106Q65 130 107 101Q78 138 30 106ZM58 40C81 27 102 55 91 72Q90 41 58 40Z')+flecks([[110,18,4],[38,64,3],[9,21,3]]),
    // Hooked grain burns back toward the left.
    path(scar,'M11 144C39 114 65 131 98 116Q131 103 144 63V105C115 145 54 134 35 144ZM96 0Q133 12 144 48V18L127 0Z')+
    path(red,'M0 19C51 -6 105 11 119 55L126 40Q140 89 98 111L109 110C88 130 53 123 32 101Q22 90 0 124V83C36 53 46 95 65 95C103 99 111 54 78 37L87 48C64 25 40 26 0 41Z')+
    path(red,'M8 95C1 73 22 62 13 26Q32 39 32 50C56 31 79 59 78 76Q51 49 31 72L36 64Z')+
    path(gold,'M0 107C9 80 30 66 20 44Q36 52 29 73C63 67 47 108 90 94Q65 116 40 93Q22 78 0 116ZM57 17C114 11 151 86 80 111Q104 96 107 77L100 79C116 47 87 24 57 17Z')+
    path(light,'M16 90Q36 65 56 99C34 86 35 82 16 90ZM96 36Q136 67 100 96Q121 68 96 36Z')+flecks([[50,41,4],[93,129,3],[130,14,3]]),
    // Long, open bands wick the fire diagonally across the third block.
    path(scar,'M0 22C19 39 57 21 63 0H81Q67 44 24 43Q8 43 0 52ZM101 144Q106 119 144 111V127L121 144Z')+
    path(red,'M66 86C93 62 100 52 96 32Q109 41 107 57Q118 49 117 32Q126 64 94 77ZM0 70C27 51 54 60 67 18L69 37Q90 24 94 0H112C105 69 36 53 0 95ZM10 144Q26 97 16 62L35 97C70 66 113 76 139 5L144 46C131 76 84 84 63 103L75 102Q42 118 39 144ZM61 144Q62 97 144 79V94Q91 107 78 144Z')+
    path(gold,'M76 81Q104 63 102 46Q112 69 76 81ZM4 82Q56 60 62 39L59 53Q88 47 102 13Q94 51 49 62ZM20 144C41 71 110 101 133 39C126 82 92 78 72 98L75 90Q40 106 30 144ZM65 144Q77 98 123 92Q92 99 76 144Z')+
    path(light,'M31 121Q40 92 98 78C75 95 59 86 31 121ZM56 56L89 37Q84 50 56 56Z')+flecks([[37,41,4],[119,113,4],[113,33,3]]))
  const burning={wood:tile('scorch',()=>grain('65332a')+ember)}

  // Angular growth rings open into branching ice veins.
  const iceWood=pick(
    path(blue,'M0 37L43 5L93 5L126 36L139 77L117 117L74 136L30 122L9 84L23 46L59 26L96 39L109 72L89 98L62 101L47 81L56 59L77 60L62 75L69 85L86 81L93 66L83 51L59 44L34 60L28 83L44 109L75 117L106 102L122 72L111 42L86 20L47 21L0 58ZM0 104L42 144H20L0 126ZM109 144L144 111V134L132 144Z')+
    path(white,'M0 37L43 5L74 5L44 14L0 47ZM9 84L23 46L59 26L96 39L59 34L30 52ZM47 81L56 59L77 60L60 65ZM44 109L75 117L106 102L122 72L116 106L75 126Z'),
    path(blue,'M0 17L52 4L96 16L120 48L120 83L92 114L51 114L26 93L0 123V98L26 72L55 96L86 96L104 76L99 50L86 32L49 22L0 39ZM0 62L35 43L65 51L78 78L56 64L33 61L0 84ZM10 144L45 122L95 122L119 106L144 60V102L111 131L51 136L35 144ZM100 0L144 46V21L124 0Z')+
    path(white,'M0 17L52 4L96 16L120 48L91 22L51 13L0 28ZM0 62L35 43L65 51L35 51ZM26 72L55 96L86 96L104 76L90 104L51 104ZM44 122H95L119 106L100 129Z'),
    path(blue,'M0 18L32 22L64 0H85L56 31L0 49ZM0 70L69 39L99 0H113L82 57L29 73L0 99ZM12 144L34 100L116 49L144 6V48L100 82L52 103L29 144ZM63 144L79 108L144 78V95L96 118L79 144ZM105 144L144 111V128L129 144Z')+
    path(white,'M0 70L69 39L99 0L76 46L0 81ZM12 144L34 100L116 49L144 6L122 57L41 105ZM63 144L79 108L144 78L86 115Z'))
  // Write the points directly so rotated ice veins have tight SVG bounds.
  function twig(x,y,angle,s=1,color=white){
    const a=angle*Math.PI/180, c=s*Math.cos(a), t=s*Math.sin(a)
    const points=[[-3,1],[-3,-21],[-20,-39],[-16,-43],[-3,-30],[-3,-45],[-15,-58],[-11,-62],[-3,-54],[0,-77],[3,-54],[11,-62],[15,-58],[3,-45],[3,-30],[16,-43],[20,-39],[3,-21],[3,1]]
    return path(color,'M'+points.map(([u,v])=>[(x+c*u-t*v).toFixed(2),(y+t*u+c*v).toFixed(2)].join(' ')).join('L')+'Z')
  }
  const frozen={
    wood:tile('rime',()=>iceWood+pick(twig(137,139,-44,1.01),twig(7,136,39,.93),twig(134,137,-49,1.17))),
    glass:tile('rime',()=>path('bcebf1',bands[index])+pick(
      path(blue,'M0 114L63 51L49 83L103 44L62 99L144 62V80L78 112L96 144H0Z')+twig(9,135,45,1.52),
      path(blue,'M144 135L70 101L96 99L34 44L96 78L79 20L144 83Z')+twig(136,127,-45,1.52),
      path(blue,'M0 60L64 108L44 74L108 109L56 52L122 55L40 0H0Z')+twig(9,9,135,1.52)
    )),
    iron:tile('rime',()=>change(
      path(indigo,'M72 13L131 72L72 131L13 72ZM0 106L38 144H19L0 125Z')+
      path(sky,'M72 24L120 72L72 120L24 72Z')+dot(indigo,18,18,7)+dot(indigo,126,126,7)+
      [0,90,180,270].map(a=>twig(72,72,a,.88)).join('')+path(indigo,'M72 51L93 72L72 93L51 72Z')+dot(white,72,72,10)+
      path(white,'M0 41L23 68L11 67ZM92 144L113 102L114 120Z'))),
    stone:tile('rime',()=>change(
      path(blue,'M0 84L50 43L85 38L130 0H144V37L102 72L63 77L0 126ZM78 144L113 110L144 105V119L123 124L102 144Z')+
      path(white,'M0 46L43 16L83 0H96L50 25L0 61ZM0 94L45 56L47 28L52 53L87 45L123 17L104 45L144 42L97 56L55 65L42 97L40 73ZM77 144L113 110L106 90L120 109L144 105L118 119Z')+
      twig(4,122,53,.84)))
  }

  // Substitute the leaf and petal silhouettes in their original local frames.
  // Each frond keeps its lean, stem, attachment point and spacing.
  const leaf=/<path fill="#(\w+)" d="M0 0Q-20 -20 0 -40Q20 -20 0 0Z"\/>/g
  const facet=(c)=>path(c==='406149'?indigo:blue,'M0 0L-12 -17L-9 -28L0 -40L11 -24L11 -13Z')+
    path(white,'M0 -4L-8 -18L0 -36L3 -17L8 -21Z')
  const curl=(k,small=false)=>group('scale('+(k%2?1:-1)+' 1)',
    path(red,'M0 0C-20 -9 -5 -26 -12 -38Q-2 -35 2 -24Q8 -30 7 -40C20 -19 12 -6 0 0Z')+
    path(gold,'M0 0Q-8 -7 -5 -25L2 -13L8 -24Q10 -8 0 0Z')+
    (small?'':path(light,'M0 -2L-2 -13L5 -9Z')))
  for(const name of ['branch','flowers','fern']){
    const base=name==='flowers'
      ? art[name].replace(/translate\((69|78) 127\)/g,'translate($1 118)')
      : art[name]
    frozen[name]=recolor(base.replace(leaf,(_,c)=>facet(c)),{
      '8d5529':indigo,'406149':indigo,ffa11b:blue,'843f23':indigo,ffda6a:white
    })
    let i=0
    const fireLeaves=base.replace(leaf,(_,color)=>{
      const k=i++
      if(name==='flowers' && color==='d96133'){
        const petal=(k-2)%6
        return petal===3?path(coal,'M0 0L-10 -19L0 -33L9 -16Z'):
          petal===0?group('scale(.95 1.22)',curl(index+k)):curl(index+k,true)
      }
      const spent=name==='fern' ? [1,2,4].includes(k%9) : name==='flowers' ? k===index%2 : k===[0,3,4][index]
      return spent?path(coal,'M0 0L-9 -18L-5 -29L0 -21L6 -33Q14 -11 0 0Z'):curl(index+k,name==='fern')
    })
    burning[name]=recolor(fireLeaves,{'8d5529':coal,'406149':coal,ffa11b:gold,'843f23':coal,ffda6a:light})+
      (name==='branch'?flecks(pick([[28,42,4],[103,11,3],[119,94,4]],[[112,41,4],[45,19,3],[24,88,4]],[[31,62,4],[95,29,3],[119,102,4]])):
       name==='flowers'?flecks(pick([[36,24,4],[105,40,3]],[[110,37,4],[29,27,3]],[[23,55,4],[101,45,3]])):
       flecks(pick([[31,39,4],[112,30,3]],[[42,49,3],[117,47,4]],[[38,58,4],[101,57,3]])))
  }

  // Moss grows in lobes. The advancing hot edge leaves a blackened base.
  const mound=body=>pick(body,group('translate(144 9) scale(-1 .9375)',body),group('translate(3 24) scale(.93 .833333)',body))
  burning.moss=mound(
    path(red,'M7 144Q3 115 28 106Q17 85 42 76L43 55L56 64Q58 42 79 50Q87 44 87 29Q104 44 102 74Q138 78 126 106Q142 121 136 144Z')+
    path(gold,'M8 144Q6 119 34 110Q25 89 49 83L46 69L60 81Q65 53 81 57L93 47Q95 79 79 86Q105 71 120 90Q115 96 124 115L136 144Z')+
    path(coal,'M7 144Q3 115 28 112Q21 94 44 90Q52 90 66 99Q53 84 78 69Q88 87 72 100Q81 86 101 86Q122 87 116 112Q140 113 136 144Z')+
    path(scar,'M25 144Q19 122 43 119Q30 97 46 95Q74 120 98 92Q122 103 98 114Q86 138 72 124Q48 116 44 144Z')+
    path(light,'M13 130Q11 115 27 111L42 110Q23 115 13 130ZM64 76L70 57L85 59ZM83 91Q97 72 113 87Q95 83 83 91Z')+
    dot(gold,46,109,6)+dot(gold,100,101,6)+dot(red,81,133,5)+dot(red,25,138,4)+flecks([[27,74,4],[66,30,4],[116,57,4]]))
  frozen.moss=mound(
    path(indigo,'M6 144L13 112L28 103L31 83L51 77L54 57L81 43L105 65L107 87L130 99L136 144Z')+
    path(sky,'M11 133L18 114L39 107L38 89L59 85L60 63L81 49L97 68L101 94L124 104L132 144H113L96 118L77 123L56 105L38 125Z')+
    path(white,'M31 83L51 77L54 57L81 43L105 65L79 54L64 65L62 93L47 88L35 107ZM81 102L107 87L130 99L106 96L94 108Z')+
    twig(79,61,28,.67,blue)+twig(76,60,-43,.6,blue)+dot(sky,42,132,6)+dot(white,110,114,5)+dot(sky,73,128,5))

  // Rope strands heat up along the twist, split at the knot and fuse below it.
  const offset=pick(0,24,-24)
  const knot=body=>group('translate(0 '+offset+')',body)
  const twists=(inks)=>Array.from({length:6},(_,i)=>group('translate(0 '+i*24+')',
    path(inks[Number(i*24>50+offset)],'M58 12L86 0V10L58 24Z'))).join('')
  burning.rope=path(coal,'M58 0H86V144H58Z')+twists(['bd6730','764033'])+knot(
    path(red,'M62 105C34 89 29 62 37 32Q41 50 58 56L86 48L101 27Q96 50 107 61C125 84 86 93 86 105L58 119Z')+
    path(gold,'M54 98Q35 75 43 54L57 65L87 55L100 43Q99 59 107 74L85 93L58 110Z')+
    path(coal,'M42 62L94 47L104 81L51 98Z')+
    path(red,'M48 65L78 57L70 70L97 63L101 79L56 92Z')+
    path(light,'M41 75L88 57L74 70L106 65L62 83L69 72Z')+
    path(red,'M58 37L86 24L86 34L58 48Z')+flecks([[114,44,4],[24,60,3],[40,102,4]]))
  frozen.rope=path(indigo,'M58 0H86V144H58Z')+twists([sky,sky])+knot(
    path(blue,'M43 56L93 43L108 81L97 85L92 117L82 90L53 100L46 83L35 75Z')+
    path(white,'M43 56L93 43L74 56L79 65L106 60L84 75L56 86L67 72L44 77L58 62Z')+
    path(sky,'M48 61L75 54L57 70ZM89 84L97 78L92 103Z')+
    twig(64,67,-55,.71,blue)+twig(82,79,56,.69,blue))
  frozen.rod=path(indigo,'M39 0H105L91 22H87V122H91L105 144H39L53 122H57V22H53Z')+
    path(sky,'M48 5H95L80 22V121L95 139H48L64 121V22Z')+
    path(white,'M48 5H94L59 14ZM65 19L72 39V119L64 124ZM50 139L86 131L94 139Z')+
    group('translate(0 '+pick(0,16,-15)+')',path(blue,'M42 72L72 39L102 72L72 105Z')+
      [0,90,180,270].map(a=>twig(72,72,a,.37)).join('')+dot(indigo,72,72,7))
  // Freezing splits the wave bands into jagged floes, with air pockets
  // caught under the front. Thawing opens channels through the ice.
  const freezing=murky=>tile(murky?'murky':'water',(dark,glint,base,edge)=>{
    const deep=murky?'46564d':edge, mid=murky?'6a8876':dark
    return pick(
      path(mid,'M0 61Q33 39 72 61T144 61V144H0Z')+
      path(sky,'M0 0H144V21L116 44L75 38L37 95L18 63L0 79Z')+
      path(white,'M0 35L32 9L84 26L116 20L144 6L119 33L81 35L36 21ZM15 29L36 76L41 47L69 36L37 95Z'),
      path(mid,'M0 61Q36 85 72 61T144 61V144H0Z')+
      path(sky,'M0 0H144V76L120 56L93 98L80 46L41 59L0 35Z')+
      path(white,'M0 13L40 32L98 9L144 31L99 22L40 47ZM81 33L95 74L109 36L121 54L93 98Z'),
      path(mid,'M0 70Q38 42 72 62T144 62V144H0Z')+
      path(sky,'M0 0H144V49L110 88L85 55L50 64L15 36L0 55Z')+
      path(white,'M0 29L28 9L89 28L111 19L144 30L111 33L85 42L24 21ZM17 34L52 48L85 53L50 64ZM87 55L110 70L134 50L110 88Z')
    )+path(deep,'M0 112Q36 92 72 112T144 112V144H0Z')+
    pick(twig(121,8,-149,.83),twig(20,9,147,.86),twig(65,6,167,.9))+
    dot(murky?'dbc484':white,pick(90,46,74),84,6)+dot(murky?'dbc484':white,pick(67,64,45),99,4)
  })
  const thawing=tile('water',(dark,glint,base,edge)=>path(dark,'M0 92Q36 64 72 92T144 92V144H0Z')+
    pick(path(sky,'M0 0H144V32L94 73L84 45L42 99L0 60ZM92 112L140 71L144 118Z')+twig(10,10,133,1.19),
      path(sky,'M0 0H144V75L96 96L74 40L40 63L0 40ZM0 69L58 105L0 113Z')+twig(129,10,-140,1.17),
      path(sky,'M0 0H144V45L121 35L83 72L36 48L0 76ZM26 70L84 96L27 115Z')+twig(62,8,161,.91))+
    path(edge,'M0 119Q36 102 72 119T144 119V144H0Z')+
    dot(white,pick(66,71,106),91,6)+dot(white,pick(77,58,95),106,4))
  return {burning,frozen,freezing,thawing}
}
