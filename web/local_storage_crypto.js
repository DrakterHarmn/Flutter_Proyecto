/* Private local data: AES-GCM with a non-extractable key stored in IndexedDB.
   This protects stored payloads, not code running with access to this origin. */
(() => {
  'use strict';
  let databasePromise;
  let keyPromise;

  function database() {
    if (!globalThis.isSecureContext || !globalThis.crypto?.subtle || !globalThis.indexedDB) {
      return Promise.reject(new Error('El almacenamiento privado necesita HTTPS o localhost e IndexedDB.'));
    }
    if (!databasePromise) {
      databasePromise = new Promise((resolve, reject) => {
        const request = indexedDB.open('alquiler-private-v1', 1);
        request.onupgradeneeded = () => {
          request.result.createObjectStore('keys');
          request.result.createObjectStore('photos');
        };
        request.onsuccess = () => {
          const db = request.result;
          db.onversionchange = () => { db.close(); databasePromise = undefined; keyPromise = undefined; };
          resolve(db);
        };
        request.onerror = () => reject(request.error);
        request.onblocked = () => reject(new Error('Cierra otras pestañas para abrir el almacenamiento privado.'));
      }).catch(error => { databasePromise = undefined; throw error; });
    }
    return databasePromise;
  }

  async function read(storeName, id) {
    const db = await database();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readonly');
      const request = tx.objectStore(storeName).get(id);
      tx.oncomplete = () => resolve(request.result ?? null);
      tx.onabort = () => reject(tx.error ?? new Error('No se pudo leer el almacenamiento privado.'));
    });
  }

  async function write(storeName, id, value) {
    const db = await database();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readwrite');
      const store = tx.objectStore(storeName);
      if (value === undefined) store.delete(id); else store.put(value, id);
      tx.oncomplete = () => resolve();
      tx.onabort = () => reject(tx.error ?? new Error('No se pudo guardar el almacenamiento privado.'));
    });
  }

  function key() {
    if (!keyPromise) {
      keyPromise = (async () => {
        const existing = await read('keys', 'data');
        if (existing) return existing;
        const candidate = await crypto.subtle.generateKey({name: 'AES-GCM', length: 256}, false, ['encrypt', 'decrypt']);
        const db = await database();
        // Recheck inside a write transaction to serialize simultaneous first tabs.
        return new Promise((resolve, reject) => {
          const tx = db.transaction('keys', 'readwrite');
          const store = tx.objectStore('keys');
          const request = store.get('data');
          let selected;
          request.onsuccess = () => {
            selected = request.result ?? candidate;
            if (!request.result) store.put(selected, 'data');
          };
          tx.oncomplete = () => resolve(selected);
          tx.onabort = () => reject(tx.error ?? new Error('No se pudo guardar la clave local.'));
        });
      })().catch(error => { keyPromise = undefined; throw error; });
    }
    return keyPromise;
  }

  function base64(bytes) {
    let text = '';
    for (let offset = 0; offset < bytes.length; offset += 8192) {
      text += String.fromCharCode(...bytes.subarray(offset, offset + 8192));
    }
    return btoa(text);
  }
  function bytes(text) { return Uint8Array.from(atob(text), c => c.charCodeAt(0)); }

  async function encrypt(value) {
    const iv = crypto.getRandomValues(new Uint8Array(12));
    const encrypted = await crypto.subtle.encrypt({name: 'AES-GCM', iv}, await key(), new TextEncoder().encode(value));
    return `enc:v1:web:${base64(iv)}:${base64(new Uint8Array(encrypted))}`;
  }
  async function decrypt(value) {
    if (!value.startsWith('enc:v1:web:')) throw new Error('El dato no pertenece al cifrado local de este navegador.');
    const parts = value.split(':');
    if (parts.length !== 5) throw new Error('Dato cifrado inválido.');
    const decrypted = await crypto.subtle.decrypt({name: 'AES-GCM', iv: bytes(parts[3])}, await key(), bytes(parts[4]));
    return new TextDecoder().decode(decrypted);
  }

  globalThis.rentaPrivate = Object.freeze({
    encrypt, decrypt,
    async savePhoto(value) {
      const length = bytes(value).byteLength;
      if (!length || length > 1024 * 1024) throw new Error('Cada foto debe pesar como máximo 1 MB.');
      const name = `web-photo-${crypto.randomUUID()}`;
      await write('photos', name, await encrypt(value));
      return name;
    },
    async readPhoto(name) {
      const stored = await read('photos', name);
      return stored === null ? null : decrypt(stored);
    },
    async deletePhoto(name) { await write('photos', name, undefined); },
  });
})();
