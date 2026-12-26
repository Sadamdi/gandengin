/** Kata sehari-hari untuk satu kategori, dan kata kunci yang dikenal registri berbahasa Inggris. */
const topics = [
  { category: 'Fesyen', registry: 'fashion', words: 'baju pakaian kaos kaus kemeja gamis hijab celana jaket tas dompet outfit fashion fesyen' },
  { category: 'Elektronik', registry: 'electronics', words: 'gadget elektronik gawai headset earphone speaker charger powerbank laptop hp' },
  { category: 'Perawatan kulit', registry: 'beauty', words: 'skincare serum pelembap sunscreen kosmetik makeup kecantikan jerawat kulit' },
  { category: 'Peralatan dapur', registry: 'kitchen', words: 'wajan panci kompor blender pisau dapur masak' },
  { category: 'Makanan', registry: 'food', words: 'makanan camilan cemilan snack kue kopi minuman sambal kuliner' },
  { category: 'Olahraga', registry: 'fitness', words: 'olahraga gym lari sepeda yoga sepatu' },
  { category: 'Ibu dan bayi', registry: 'baby', words: 'bayi anak ibu popok mainan' },
  { category: 'Rumah', registry: 'home', words: 'rumah furnitur kasur sprei dekorasi kamar' },
  { category: 'Buku', registry: 'books', words: 'buku novel komik bacaan' },
].map(({ words, ...topic }) => ({ ...topic, words: new Set(words.split(' ')) }));

const topicOf = (word: string) => topics.find(({ words }) => words.has(word));

export const categoryOf = (word: string) => topicOf(word)?.category;

/** Registri tidak mengenal kata Indonesia. Kalau tidak ada padanannya, kata aslinya dipakai. */
export function registryQuery(query: string): string {
  for (const word of query.toLowerCase().split(/\s+/)) {
    const topic = topicOf(word);
    if (topic) return topic.registry;
  }
  return query;
}
