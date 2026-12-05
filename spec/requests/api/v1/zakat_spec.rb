# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'API V1 Zakat', type: :request do
  let(:family) do
    Family.create!(
      name: 'API Family',
      currency: 'USD',
      locale: 'en',
      date_format: '%m-%d-%Y'
    )
  end

  let(:user) do
    family.users.create!(
      email: 'api-user@example.com',
      password: 'password123',
      password_confirmation: 'password123',
      preferences: { 'preview_features_enabled' => true }
    )
  end

  let(:api_key) do
    key = ApiKey.generate_secure_key
    ApiKey.create!(
      user: user,
      name: 'API Docs Key',
      key: key,
      scopes: %w[read_write],
      source: 'web'
    )
  end

  let(:'X-Api-Key') { api_key.plain_key }

  let!(:profile) do
    Zakat::Profile.create!(
      user: user, family: family, currency: 'USD', methodology: 'hanafi', nisab_basis: 'gold',
      hawl_start_on: Date.new(2026, 2, 18), manual_gold_price_per_gram: 100, manual_silver_price_per_gram: 1,
      manual_prices_on: Date.current
    )
  end

  let!(:calculation) do
    profile.calculations.create!(
      hawl_start_on: Date.new(2025, 3, 1), hawl_end_on: Date.new(2026, 2, 18), hijri_label: '1 Ramadan 1447 AH',
      methodology: 'hanafi', rulebook_version: 1, nisab_basis: 'gold', gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: 'manual', prices_on: Date.new(2026, 2, 18), nisab_amount: 8500,
      total_assets: 20_000, total_deductions: 0, net_wealth: 20_000, rate: 0.025, zakat_due: 500, currency: 'USD',
      rules: { 'jewelry_personal_use' => 'zakatable' }, breakdown: [], steps: []
    )
  end

  let!(:payment) do
    profile.payments.create!(calculation: calculation, amount: 200, currency: 'USD', paid_on: Date.new(2026, 3, 1), beneficiary_category: 'poor')
  end

  let!(:manual_asset) do
    profile.manual_assets.create!(name: 'Cash at home', kind: 'cash', amount: 1000, currency: 'USD')
  end

  before do
    allow(ExchangeRate).to receive(:find_or_fetch_rate).and_return(nil)
  end

  path '/api/v1/zakat/summary' do
    get 'Retrieve the caller\'s Zakat estimate' do
      tags 'Zakat'
      description 'Preview feature. The caller\'s own estimate as the Zakat dashboard shows it: rules applied, Hawl, ' \
                  'prices with their source, Nisab, every line with what decided it, and missing information. ' \
                  'An estimate under the member\'s settings, not a fatwa.'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'

      response '200', 'summary retrieved' do
        schema '$ref' => '#/components/schemas/ZakatSummary'

        run_test!
      end

      response '403', 'preview features are off' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        before { user.update!(preferences: { 'preview_features_enabled' => false }) }

        run_test!
      end

      response '404', 'Zakat is not set up yet' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        before { profile.destroy! }

        run_test!
      end
    end
  end

  path '/api/v1/zakat/calculations' do
    get 'List saved yearly Zakat records' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'

      response '200', 'yearly records listed' do
        schema '$ref' => '#/components/schemas/ZakatCalculationCollection'

        run_test!
      end
    end
  end

  path '/api/v1/zakat/calculations/{id}' do
    parameter name: :id, in: :path, type: :string, required: true, description: 'Yearly record ID'

    get 'Retrieve a saved yearly Zakat record' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'

      let(:id) { calculation.id }

      response '200', 'yearly record retrieved' do
        schema '$ref' => '#/components/schemas/ZakatCalculationDetail'

        run_test!
      end

      response '404', 'yearly record not found' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:id) { SecureRandom.uuid }

        run_test!
      end
    end
  end

  path '/api/v1/zakat/payments' do
    get 'List recorded Zakat payments' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'
      parameter name: :calculation_id, in: :query, type: :string, format: :uuid, required: false, description: 'Only payments linked to this yearly record'
      parameter name: :page, in: :query, type: :integer, required: false, description: 'Page number (default: 1)'
      parameter name: :per_page, in: :query, type: :integer, required: false, description: API_PER_PAGE_DESCRIPTION

      response '200', 'payments listed' do
        schema '$ref' => '#/components/schemas/ZakatPaymentCollection'

        run_test!
      end

      response '422', 'invalid filter' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:calculation_id) { 'not-a-uuid' }

        run_test!
      end
    end

    post 'Record a Zakat payment' do
      tags 'Zakat'
      description 'Record only: the app moves no money. A payment may settle one of the caller\'s yearly records and ' \
                  'may point at a transaction the caller can see; when amount is left out it is taken from that transaction.'
      security [ { apiKeyAuth: [] } ]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :body, in: :body, required: true, schema: {
        type: :object,
        properties: {
          payment: {
            type: :object,
            properties: {
              amount: { type: :number, description: 'Amount paid (required unless transaction_id is given)' },
              currency: { type: :string, description: 'Defaults to the yearly record\'s, else the profile\'s currency' },
              paid_on: { type: :string, format: :date, description: 'Defaults to the transaction date when transaction_id is given' },
              calculation_id: { type: :string, format: :uuid, description: 'Yearly record this payment settles' },
              transaction_id: { type: :string, format: :uuid, description: 'Transaction that records the payment' },
              beneficiary: { type: :string },
              beneficiary_category: { type: :string, description: 'One of the eight categories of Qur\'an 9:60' },
              note: { type: :string }
            }
          }
        },
        required: %w[payment]
      }

      response '201', 'payment recorded' do
        schema '$ref' => '#/components/schemas/ZakatPayment'

        let(:body) { { payment: { amount: 300, paid_on: '2026-03-15', calculation_id: calculation.id, beneficiary: 'Local food bank', beneficiary_category: 'poor' } } }

        run_test!
      end

      response '403', 'guests cannot record payments' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        before { user.update!(role: 'guest') }
        let(:body) { { payment: { amount: 10, paid_on: '2026-03-15' } } }

        run_test!
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:body) { { payment: { amount: -5, paid_on: '2026-03-15' } } }

        run_test!
      end
    end
  end

  path '/api/v1/zakat/manual_assets' do
    get 'List manual Zakat entries' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'

      response '200', 'manual entries listed' do
        schema '$ref' => '#/components/schemas/ZakatManualAssetCollection'

        run_test!
      end
    end

    post 'Create a manual Zakat entry' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :body, in: :body, required: true, schema: {
        type: :object,
        properties: {
          manual_asset: {
            type: :object,
            properties: {
              name: { type: :string },
              kind: { type: :string, description: 'cash, gold, silver, stocks, investment, business_inventory, commercial_real_estate, receivable, other_asset, short_term_debt or long_term_debt' },
              amount: { type: :number, description: 'Required except for gold and silver given by weight' },
              currency: { type: :string, description: 'Defaults to the profile currency' },
              weight_grams: { type: :number, description: 'Gold and silver only' },
              purity: { type: :number, description: 'Gold and silver only; fraction of pure metal' },
              usage: { type: :string, description: 'investment, personal_jewelry (metals only), trade or trade_waiting' },
              collectability: { type: :string, description: 'Receivables only: expected or doubtful' },
              due_within_year_amount: { type: :number, description: 'Long-term debts only' },
              currently_due_amount: { type: :number, description: 'Debts only: amount already due and unpaid now' },
              acquired_on: { type: :string, format: :date },
              valued_on: { type: :string, format: :date },
              note: { type: :string }
            },
            required: %w[name kind]
          }
        },
        required: %w[manual_asset]
      }

      response '201', 'manual entry created' do
        schema '$ref' => '#/components/schemas/ZakatManualAsset'

        let(:body) { { manual_asset: { name: 'Gold bar', kind: 'gold', weight_grams: 50, purity: 0.999, usage: 'investment' } } }

        run_test!
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:body) { { manual_asset: { name: 'Thing', kind: 'spaceship', amount: 1 } } }

        run_test!
      end
    end
  end

  path '/api/v1/zakat/manual_assets/{id}' do
    parameter name: :id, in: :path, type: :string, required: true, description: 'Manual entry ID'

    get 'Retrieve a manual Zakat entry' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      produces 'application/json'

      let(:id) { manual_asset.id }

      response '200', 'manual entry retrieved' do
        schema '$ref' => '#/components/schemas/ZakatManualAsset'

        run_test!
      end

      response '404', 'manual entry not found' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:id) { SecureRandom.uuid }

        run_test!
      end
    end

    patch 'Update a manual Zakat entry' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :body, in: :body, required: true, schema: {
        type: :object,
        properties: {
          manual_asset: {
            type: :object,
            properties: {
              name: { type: :string },
              amount: { type: :number },
              note: { type: :string }
            }
          }
        },
        required: %w[manual_asset]
      }

      let(:id) { manual_asset.id }

      response '200', 'manual entry updated' do
        schema '$ref' => '#/components/schemas/ZakatManualAsset'

        let(:body) { { manual_asset: { amount: 1500 } } }

        run_test!
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/ErrorResponse'

        let(:body) { { manual_asset: { amount: -1 } } }

        run_test!
      end
    end

    delete 'Delete a manual Zakat entry' do
      tags 'Zakat'
      security [ { apiKeyAuth: [] } ]

      let(:id) { manual_asset.id }

      response '204', 'manual entry deleted' do
        run_test!
      end
    end
  end
end
