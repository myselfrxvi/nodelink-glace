import fs from 'node:fs'

const isrcGuard = `if (/^"?[A-Z]{2}[A-Z0-9]{3}\\d{7}"?$/i.test(query.trim())) {\n`

function patchFile(filePath, target, replacement) {
  const src = fs.readFileSync(filePath, 'utf8')
  if (!src.includes(target)) {
    throw new Error(`Target not found in ${filePath}`)
  }
  fs.writeFileSync(filePath, src.replace(target, replacement), 'utf8')
}

patchFile(
  'src/sources/jiosaavn.ts',
  '    if (sourceTerm && this.recommendationTerm.includes(sourceTerm)) {\n      return this.getRecommendations(query)\n    }',
  `    if (sourceTerm && this.recommendationTerm.includes(sourceTerm)) {\n      return this.getRecommendations(query)\n    }\n    ${isrcGuard}      return this.emptyResult()\n    }`
)

patchFile(
  'src/sources/gaana.ts',
  '  ): Promise<SourceResult> {\n    try {',
  `  ): Promise<SourceResult> {\n    ${isrcGuard}      return { loadType: 'empty', data: {} }\n    }\n    try {`
)

patchFile(
  'src/sources/applemusic.ts',
  '    const searchResult = await sources.searchWithDefault(\n      decodedTrack.isrc ? `"${decodedTrack.isrc}"` : query\n    )',
  '    let searchResult = await sources.searchWithDefault(\n      decodedTrack.isrc ? `"${decodedTrack.isrc}"` : query\n    )\n    if (searchResult.loadType !== \'search\' || searchResult.data.length === 0) {\n      searchResult = await sources.searchWithDefault(query)\n    }'
)

patchFile(
  'src/utils.ts',
  '  const CHECK_INTERVAL_MS = 10 * 60 * 1000 // 10 minutes',
  '  return\n  const CHECK_INTERVAL_MS = 10 * 60 * 1000 // 10 minutes'
)

console.log('Patched jiosaavn.ts, gaana.ts, applemusic.ts, and utils.ts')
