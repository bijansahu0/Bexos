const $ = (s, r = document) => r.querySelector(s);
const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const money = n => '₹' + Number(n || 0).toFixed(0);
const DELIVERY_FEE = 20;
let _tt;
function toast(m) {
  const t = $('#toast'); t.textContent = m; t.classList.add('on');
  clearTimeout(_tt); _tt = setTimeout(() => t.classList.remove('on'), 2400);
}
const Cart = {
  items: {},
  load() { try { this.items = JSON.parse(localStorage.getItem('bx_cart') || '{}'); } catch (e) { this.items = {}; } },
  save() { try { localStorage.setItem('bx_cart', JSON.stringify(this.items)); } catch (e) {} },
  qty(id) { return this.items[id] ? this.items[id].qty : 0; },
  add(i) {
    const c = this.items[i.id] || (this.items[i.id] = { id: i.id, name: i.name, price: Number(i.price), qty: 0 });
    c.qty++; this.save();
  },
  sub(id) { const c = this.items[id]; if (!c) return; if (--c.qty <= 0) delete this.items[id]; this.save(); },
  clear() { this.items = {}; this.save(); },
  list() { return Object.values(this.items); },
  count() { return this.list().reduce((a, c) => a + c.qty, 0); },
  subtotal() { return this.list().reduce((a, c) => a + c.qty * c.price, 0); },
  total() { return this.count() ? this.subtotal() + DELIVERY_FEE : 0; }
};
Cart.load();
