<template>
  <div class="min-h-screen bg-gray-50 p-8">
    <div class="max-w-4xl mx-auto">
      <Link href="/" class="text-sm text-muted hover:underline">
         ← Back to Dashboard
      </Link>
      <h1 class="text-3xl font-bold text-highlighted mb-2">Transactions</h1>
      <p class="text-muted mb-6">{{ filteredTransactions.length }} transactions</p>

      <div class="mb-4">
        <USelect v-model="selectedType" :items="typeOptions" class="w-48" />
        <USelect v-model="selectedCategory" :items="categoryOptions" class="w-48"/>
        <USelect v-model="selectedPerson" :items="personOptions" class="w-48" />
        <UButton variant="ghost" color="neutral" @click="clearFilters">
          Clear filters
        </UButton>
      </div>

      <UTable :data="filteredTransactions" :columns="columns">
        <template #category-cell="{ row }">
          <span v-if="row.original.category" class="inline-flex items-center gap-2">
          <span
            class="inline-block w-3 h-3 rounded-full"
            :style="{ backgroundColor: row.original.category_color }"
          ></span>
            {{ row.original.category }}
          </span>
          <span v-else class="text-muted">—</span>
        </template>

        <template #amount-cell="{ row }">
          <span :class="row.original.transaction_type === 'income' ? 'text-emerald-600' : 'text-red-600'">
            {{ row.original.transaction_type === 'income' ? '+' : '-' }}{{ formatAmount(row.original.amount) }} JOD
          </span>
        </template>
      </UTable>
    </div>
  </div>
</template>

<script setup>
import { Link } from '@inertiajs/vue3'
import { ref, computed } from 'vue'

const props = defineProps({
  transactions: Array,
  categories: Array
})

const filteredTransactions = computed(() => {
  return props.transactions.filter((t) => {
    const typeMatch = selectedType.value === 'all' || t.transaction_type === selectedType.value
    const categoryMatch = selectedCategory.value === 'all' || t.category === selectedCategory.value
    const personMatch = selectedPerson.value === 'all' || t.spent_by === selectedPerson.value
    return typeMatch && categoryMatch && personMatch
  })
})

const selectedType = ref('all')
const selectedCategory = ref('all')
const selectedPerson = ref('all')

const typeOptions = [
  { label: 'All types', value: 'all' },
  { label: 'Income', value: 'income' },
  { label: 'Expense', value: 'expense' }
]

const categoryOptions = computed(() => [
  { label: 'All categories', value: 'all' },
  ...props.categories.map(c => ({ label: c.name, value: c.name }))
])

const personOptions = computed(() => {
  const allNames = props.transactions
                 .map(t => t.spent_by)
                 .filter(name => name)
  const uniqueNames = [...new Set(allNames)]
  return [
    { label: 'All people', value: 'all' },
    ...uniqueNames.map(name => ({ label: name, value: name }) )
  ]
})

const clearFilters = () => {
  selectedType.value = 'all'
  selectedCategory.value = 'all'
  selectedPerson.value = 'all'
}

const columns = [
  { accessorKey: 'date', header: 'Date' },
  { accessorKey: 'description', header: 'Description' },
  { accessorKey: 'transaction_type', header: 'Type' },
  { accessorKey: 'category', header: 'Category' },
  { accessorKey: 'spent_by', header: 'Spent by' },
  { accessorKey: 'amount', header: 'Amount' }
]

const formatAmount = (amount) => {
  return Number(amount).toLocaleString('en-US', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  })
}
</script>
