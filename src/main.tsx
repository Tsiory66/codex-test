import { useEffect, useMemo, useState } from 'react'
import { Bell, ChevronDown, Compass, Heart, MapPin, MessageCircle, Settings2, SlidersHorizontal, Sparkles, Timer, X } from 'lucide-react'
import { createRoot } from 'react-dom/client'
import { supabase } from './lib/supabase'
import './styles.css'

const communes = ['Analakely', 'Antaninarenina', 'Tsaralalàna', 'Isotry', 'Behoririka', 'Anosy', 'Mahamasina', 'Andravoahangy', 'Ankadifotsy', '67 Ha', 'Ampefiloha', 'Ankorondrano', 'Androhibe', 'Ivandry', 'Ankatso', 'Alarobia', 'Ambatobe', 'Ambohipo', 'Ivato', 'Tanjombato']
const people = [
  { name: 'Fara', age: 24, place: 'Ankorondrano', time: '04:32', color: 'fara', tag: 'Café ou balade ?', urgent: true },
  { name: 'Mialy', age: 26, place: 'Ivandry', time: '18 min', color: 'mialy', tag: 'Un verre ce soir', urgent: false },
  { name: 'Hery', age: 28, place: 'Ambatobe', time: '42 min', color: 'hery', tag: 'Une rencontre spontanée', urgent: false }
]

function App() {
  const [screen, setScreen] = useState<'dispos' | 'discover' | 'chat'>('dispos')
  const [filters, setFilters] = useState(false)
  const [chosen, setChosen] = useState<string[]>(['Ivandry', 'Ankorondrano'])
  const [minutes, setMinutes] = useState(20)
  const [liked, setLiked] = useState(false)
  const [ready, setReady] = useState(false)
  const [userId, setUserId] = useState<string>()
  const [profiles, setProfiles] = useState(people)
  useEffect(() => { if (supabase) void supabase.auth.getSession().then(({ data }) => { setUserId(data.session?.user.id); setReady(true) }) }, [])
  const selection = useMemo(() => chosen.length ? chosen.join(' · ') : 'Toutes les communes', [chosen])
  const toggleCommune = (name: string) => setChosen(current => current.includes(name) ? current.filter(x => x !== name) : [...current, name])
  useEffect(() => {
    if (!supabase) return
    void supabase.rpc('discover_profiles', { p_communes: chosen, p_min_minutes: minutes, p_sort: 'urgency' }).then(({ data, error }) => {
      if (error || !data?.length) return
      setProfiles(data.map(profile => ({ name: profile.display_name, age: new Date().getFullYear() - new Date(profile.birthdate).getFullYear(), place: profile.commune ?? 'Antananarivo', time: profile.expires_at ? `${Math.max(1, Math.ceil((new Date(profile.expires_at).getTime() - Date.now()) / 60000))} min` : 'Programmé', color: 'mialy', tag: profile.scheduled_label ?? 'Disponible maintenant', urgent: Boolean(profile.expires_at && new Date(profile.expires_at).getTime() - Date.now() < 300000) }))
    })
  }, [chosen, minutes])
  const applyFilters = () => {
    if (supabase && userId) void supabase.from('search_preferences').upsert({ profile_id: userId, commune_filter: chosen, radius_km: 12, age_min: 22, age_max: 32, availability_types: ['live', 'scheduled'], min_minutes_remaining: minutes, sort_by: 'urgency' })
    setFilters(false)
  }
  return <main className="app-shell">
    <header><div className="brand"><span className="brand-mark">m</span><span>manitra</span></div><button className="icon-button" aria-label="Notifications"><Bell size={20}/><i /></button></header>
    <section className="top-copy"><p className="eyebrow">ANTANANARIVO · MAINTENANT</p><h1>{screen === 'discover' ? 'Découvre quelqu’un.' : screen === 'chat' ? 'Tes conversations.' : 'Qui est dispo ?'}</h1><p>{screen === 'dispos' ? 'Les belles occasions n’attendent pas.' : screen === 'discover' ? 'Des profils choisis pour toi, à Tana.' : 'Un match peut commencer en un message.'}</p></section>
    {screen === 'dispos' && <>
      <div className="filter-row"><button className="location-chip"><MapPin size={15}/>{selection}<ChevronDown size={14}/></button><button className="filter-button" onClick={() => setFilters(true)}><SlidersHorizontal size={17}/>Filtres</button></div>
      <div className="live-banner"><span className="live-dot"/><div><b>DISPONIBLES EN DIRECT</b><small>Triées par urgence</small></div><Timer size={20}/></div>
      <section className="profiles">{profiles.map((person, i) => <article className={`person-card ${person.color}`} key={`${person.name}-${i}`}>
        <div className="card-top"><span className={person.urgent ? 'urgent badge' : 'badge'}>{person.urgent ? '●  BIENTÔT EXPIRÉ' : '●  DISPONIBLE'}</span><button className="more">•••</button></div>
        <div className="card-bottom"><p className="time"><Timer size={15}/>{person.time} <span>restantes</span></p><h2>{person.name}, {person.age}</h2><p className="place"><MapPin size={15}/>{person.place} · à {i + 1} km</p><p className="prompt">{person.tag}</p></div>
      </article>)}</section>
      <button className="see-more">Voir plus de personnes <span>→</span></button>
    </>}
    {screen === 'discover' && <section className="discover-card"><div className="discovery-image"><span className="badge">● NOUVEAU</span><div className="discover-info"><h2>Soa, 25</h2><p><MapPin size={15}/>Analakely · 1,4 km</p></div></div><div className="action-row"><button className="round pass"><X/></button><button className="round star"><Sparkles/></button><button className="round like" onClick={() => setLiked(true)}><Heart fill={liked ? 'currentColor' : 'none'}/></button></div><p className="swipe-tip">Glisse, ou choisis une action</p></section>}
    {screen === 'chat' && <section className="empty-chat"><div className="chat-orb"><MessageCircle size={34}/></div><h2>Pas encore de messages</h2><p>Un like mutuel ouvre la conversation. À toi de jouer !</p><button onClick={() => setScreen('discover')}>Découvrir des profils</button></section>}
    <nav><button className={screen === 'dispos' ? 'active' : ''} onClick={() => setScreen('dispos')}><Timer/><span>Dispos</span></button><button className={screen === 'discover' ? 'active' : ''} onClick={() => setScreen('discover')}><Compass/><span>Découvrir</span></button><button className={screen === 'chat' ? 'active' : ''} onClick={() => setScreen('chat')}><MessageCircle/><span>Messages</span></button><button><Heart/><span>Likes</span></button></nav>
    {filters && <div className="overlay" onClick={() => setFilters(false)}><aside className="filters" onClick={e => e.stopPropagation()}><div className="sheet-head"><div><p className="eyebrow">PERSONNALISER</p><h2>Les filtres</h2></div><button className="icon-button" onClick={() => setFilters(false)}><X/></button></div><label>Communes <span>{chosen.length} sélectionnée{chosen.length > 1 ? 's' : ''}</span></label><div className="communes">{communes.map(name => <button className={chosen.includes(name) ? 'selected' : ''} onClick={() => toggleCommune(name)} key={name}>{name}</button>)}</div><label>Distance <strong>12 km</strong></label><input type="range" min="1" max="30" defaultValue="12"/><label>Âge <strong>22 — 32 ans</strong></label><div className="range-pair"><input type="range" min="18" max="60" defaultValue="22"/><input type="range" min="18" max="60" defaultValue="32"/></div><label>Disponibilité</label><div className="checks"><button className="checked">✓ Live maintenant</button><button className="checked">✓ Programmée</button></div><label>Temps restant minimum <strong>{minutes} min</strong></label><input type="range" min="0" max="120" value={minutes} onChange={e => setMinutes(+e.target.value)}/><label>Tri</label><select defaultValue="urgency"><option value="urgency">Urgence · expiration proche</option><option>Distance</option><option>Récemment actif</option><option>Nouveaux profils</option></select><button className="apply" onClick={applyFilters}>{ready ? 'Appliquer les filtres' : 'Appliquer les filtres'} <Settings2 size={17}/></button></aside></div>}
  </main>
}
createRoot(document.getElementById('root')!).render(<App />)
