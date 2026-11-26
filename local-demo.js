function createLocalDemo(blankRecords, storage = localStorage, locks = navigator.locks) {
  const key = 'tierra_crm_demo_v1';

  function load() {
    const saved = storage.getItem(key);
    return saved === null ? blankRecords() : JSON.parse(saved);
  }

  function commit(changes) {
    if (!locks) throw new Error('Open the demo on localhost in a current browser to save records.');
    return locks.request(key, () => {
      const records = load();
      for (const change of changes) {
        const { form_key: formKey, id, property_id: propertyId, revision, payload, op } = change;
        const rows = records[formKey];
        const index = rows.findIndex(row => row._id === id);
        const existing = rows[index];
        if ((existing?._rev ?? 0) !== revision || (existing && existing.A !== propertyId)) {
          throw new Error('This record changed. Refresh data and try again.');
        }
        if (op === 'delete') {
          if (!existing) throw new Error('This record no longer exists.');
          if (formKey === 's3' && Object.keys(records).some(key =>
            key !== 's3' && records[key].some(row => row.A === propertyId)
          )) {
            throw new Error('Delete linked records before deleting this lead.');
          }
          rows.splice(index, 1);
          continue;
        }
        if (formKey !== 's3' && !records.s3.some(row => row.A === propertyId)) {
          throw new Error('The linked property no longer exists.');
        }
        const row = { ...payload, _id: id, _rev: revision + 1 };
        if (existing) rows[index] = row;
        else rows.push(row);
      }
      storage.setItem(key, JSON.stringify(records));
    });
  }

  return { load, commit };
}
