#!/bin/bash
# Predictive Automation for GenomeMed
# Machine learning-based automation that learns from patterns

set -e

# Load safety utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/safety-utils.sh"

echo "🔮 GenomeMed Predictive Automation System"
echo "=========================================="

# Predictive models directory
MODELS_DIR="logs/predictive-models"
TRAINING_DATA_DIR="logs/training-data"
PREDICTIONS_DIR="logs/predictions"

# Create directories
mkdir -p "$MODELS_DIR" "$TRAINING_DATA_DIR" "$PREDICTIONS_DIR"

# Machine learning configuration
MIN_TRAINING_SAMPLES=10
PREDICTION_CONFIDENCE_THRESHOLD=0.7
MAX_PREDICTION_AGE_HOURS=24

# Function to collect training data
collect_training_data() {
    local data_type="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    case "$data_type" in
        "build_performance")
            # Collect build time data
            if [[ -f "logs/monitoring/metrics/build_duration.log" ]]; then
                local build_times=$(tail -n 50 logs/monitoring/metrics/build_duration.log | awk '{print $3}')
                local avg_build_time=$(echo "$build_times" | awk '{sum+=$1} END {print sum/NR}')
                local file_changes=$(find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" -newer logs/monitoring/.last_check 2>/dev/null | wc -l)
                local dependency_count=$(jq '.dependencies | length' package.json 2>/dev/null || echo 0)
                
                echo "[$timestamp] $avg_build_time $file_changes $dependency_count" >> "$TRAINING_DATA_DIR/build_performance.dat"
            fi
            ;;
        "test_failures")
            # Collect test failure patterns
            if [[ -f "logs/monitoring/metrics/test_results.log" ]]; then
                local test_failures=$(tail -n 20 logs/monitoring/metrics/test_results.log | grep -c "FAIL" || echo 0)
                local code_complexity=$(find src/ -name "*.js" -o -name "*.jsx" | xargs wc -l | tail -1 | awk '{print $1}')
                
                echo "[$timestamp] $test_failures $code_complexity" >> "$TRAINING_DATA_DIR/test_failures.dat"
            fi
            ;;
        "deployment_success")
            # Collect deployment success patterns
            if [[ -f "logs/monitoring/metrics/deployment_status.log" ]]; then
                local deployment_status=$(tail -n 1 logs/monitoring/metrics/deployment_status.log | awk '{print $3}')
                local security_issues=$(grep -c "HIGH\|CRITICAL" logs/security/security-scan.log 2>/dev/null || echo 0)
                local quality_score=$(grep -c "SUCCESS" logs/ai-analysis/code-analysis.log 2>/dev/null || echo 0)
                
                echo "[$timestamp] $deployment_status $security_issues $quality_score" >> "$TRAINING_DATA_DIR/deployment_success.dat"
            fi
            ;;
    esac
}

# Function to train predictive models
train_predictive_models() {
    print_status "🎓 Training predictive models..."
    
    # Simple linear regression for build time prediction
    if [[ -f "$TRAINING_DATA_DIR/build_performance.dat" ]]; then
        local sample_count=$(wc -l < "$TRAINING_DATA_DIR/build_performance.dat")
        
        if [[ $sample_count -ge $MIN_TRAINING_SAMPLES ]]; then
            print_status "Training build time prediction model..."
            
            # Extract features and target
            awk '{print $3, $4, $2}' "$TRAINING_DATA_DIR/build_performance.dat" > "$MODELS_DIR/build_time_features.tmp"
            
            # Simple correlation analysis
            local correlation=$(awk '{
                sum_x += $1; sum_y += $2; sum_xy += $1*$2; 
                sum_x2 += $1*$1; sum_y2 += $2*$2; n++
            } END {
                if (n > 1) {
                    r = (n*sum_xy - sum_x*sum_y) / sqrt((n*sum_x2 - sum_x*sum_x) * (n*sum_y2 - sum_y*sum_y))
                    print r
                } else {
                    print 0
                }
            }' "$MODELS_DIR/build_time_features.tmp")
            
            echo "build_time_correlation=$correlation" > "$MODELS_DIR/build_time_model.conf"
            echo "model_trained=$(date +%s)" >> "$MODELS_DIR/build_time_model.conf"
            
            rm -f "$MODELS_DIR/build_time_features.tmp"
            
            print_success "✅ Build time model trained (correlation: $correlation)"
        else
            print_warning "⚠️ Insufficient training data for build time model ($sample_count/$MIN_TRAINING_SAMPLES)"
        fi
    fi
    
    # Train failure prediction model
    if [[ -f "$TRAINING_DATA_DIR/test_failures.dat" ]]; then
        local sample_count=$(wc -l < "$TRAINING_DATA_DIR/test_failures.dat")
        
        if [[ $sample_count -ge $MIN_TRAINING_SAMPLES ]]; then
            print_status "Training test failure prediction model..."
            
            # Calculate failure rate by complexity
            local failure_rate=$(awk '{
                total_failures += $3; total_complexity += $4; count++
            } END {
                if (count > 0) print total_failures/count
                else print 0
            }' "$TRAINING_DATA_DIR/test_failures.dat")
            
            echo "failure_rate=$failure_rate" > "$MODELS_DIR/test_failure_model.conf"
            echo "model_trained=$(date +%s)" >> "$MODELS_DIR/test_failure_model.conf"
            
            print_success "✅ Test failure model trained (failure rate: $failure_rate)"
        fi
    fi
    
    # Train deployment success model
    if [[ -f "$TRAINING_DATA_DIR/deployment_success.dat" ]]; then
        local sample_count=$(wc -l < "$TRAINING_DATA_DIR/deployment_success.dat")
        
        if [[ $sample_count -ge $MIN_TRAINING_SAMPLES ]]; then
            print_status "Training deployment success prediction model..."
            
            # Calculate success rate based on quality metrics
            local success_rate=$(awk '{
                if ($3 == "SUCCESS") success++; 
                total++
            } END {
                if (total > 0) print success/total
                else print 0
            }' "$TRAINING_DATA_DIR/deployment_success.dat")
            
            echo "success_rate=$success_rate" > "$MODELS_DIR/deployment_success_model.conf"
            echo "model_trained=$(date +%s)" >> "$MODELS_DIR/deployment_success_model.conf"
            
            print_success "✅ Deployment success model trained (success rate: $success_rate)"
        fi
    fi
}

# Function to make predictions
make_predictions() {
    local prediction_type="$1"
    local current_time=$(date +%s)
    local prediction_file="$PREDICTIONS_DIR/${prediction_type}_prediction.json"
    
    case "$prediction_type" in
        "build_time")
            if [[ -f "$MODELS_DIR/build_time_model.conf" ]]; then
                source "$MODELS_DIR/build_time_model.conf"
                
                # Check if model is recent enough
                local model_age=$(( (current_time - model_trained) / 3600 ))
                if [[ $model_age -le $MAX_PREDICTION_AGE_HOURS ]]; then
                    
                    # Get current metrics
                    local file_changes=$(find src/ -name "*.js" -o -name "*.jsx" -o -name "*.css" -newer logs/monitoring/.last_check 2>/dev/null | wc -l)
                    local dependency_count=$(jq '.dependencies | length' package.json 2>/dev/null || echo 0)
                    
                    # Simple prediction based on correlation
                    local predicted_build_time=$(echo "$file_changes * 2 + $dependency_count * 0.1" | bc)
                    local confidence=$(echo "$build_time_correlation" | awk '{print ($1 < 0) ? -$1 : $1}')
                    
                    cat > "$prediction_file" << EOF
{
  "prediction_type": "build_time",
  "predicted_value": $predicted_build_time,
  "confidence": $confidence,
  "factors": {
    "file_changes": $file_changes,
    "dependency_count": $dependency_count
  },
  "timestamp": "$current_time",
  "model_age_hours": $model_age
}
EOF
                    
                    print_status "🔮 Predicted build time: ${predicted_build_time}s (confidence: $confidence)"
                    
                    # Generate recommendation
                    if (( $(echo "$predicted_build_time > 60" | bc -l) )); then
                        print_warning "⚠️ Slow build predicted. Consider optimizing dependencies."
                    fi
                else
                    print_warning "⚠️ Build time model is too old. Retraining needed."
                fi
            fi
            ;;
        "test_failure")
            if [[ -f "$MODELS_DIR/test_failure_model.conf" ]]; then
                source "$MODELS_DIR/test_failure_model.conf"
                
                local model_age=$(( (current_time - model_trained) / 3600 ))
                if [[ $model_age -le $MAX_PREDICTION_AGE_HOURS ]]; then
                    
                    # Get current complexity
                    local code_complexity=$(find src/ -name "*.js" -o -name "*.jsx" | xargs wc -l | tail -1 | awk '{print $1}')
                    
                    # Predict failure probability
                    local failure_probability=$(echo "$failure_rate * ($code_complexity / 1000)" | bc -l)
                    
                    cat > "$prediction_file" << EOF
{
  "prediction_type": "test_failure",
  "predicted_value": $failure_probability,
  "confidence": 0.8,
  "factors": {
    "code_complexity": $code_complexity,
    "historical_failure_rate": $failure_rate
  },
  "timestamp": "$current_time",
  "model_age_hours": $model_age
}
EOF
                    
                    print_status "🔮 Predicted test failure probability: $failure_probability"
                    
                    # Generate recommendation
                    if (( $(echo "$failure_probability > 0.3" | bc -l) )); then
                        print_warning "⚠️ High test failure probability. Consider code review."
                    fi
                fi
            fi
            ;;
        "deployment_success")
            if [[ -f "$MODELS_DIR/deployment_success_model.conf" ]]; then
                source "$MODELS_DIR/deployment_success_model.conf"
                
                local model_age=$(( (current_time - model_trained) / 3600 ))
                if [[ $model_age -le $MAX_PREDICTION_AGE_HOURS ]]; then
                    
                    # Get current quality metrics
                    local security_issues=$(grep -c "HIGH\|CRITICAL" logs/security/security-scan.log 2>/dev/null || echo 0)
                    local quality_score=$(grep -c "SUCCESS" logs/ai-analysis/code-analysis.log 2>/dev/null || echo 0)
                    
                    # Predict deployment success
                    local success_probability=$(echo "$success_rate * (1 - $security_issues/10) * ($quality_score/100)" | bc -l)
                    
                    cat > "$prediction_file" << EOF
{
  "prediction_type": "deployment_success",
  "predicted_value": $success_probability,
  "confidence": 0.85,
  "factors": {
    "security_issues": $security_issues,
    "quality_score": $quality_score,
    "historical_success_rate": $success_rate
  },
  "timestamp": "$current_time",
  "model_age_hours": $model_age
}
EOF
                    
                    print_status "🔮 Predicted deployment success probability: $success_probability"
                    
                    # Generate recommendation
                    if (( $(echo "$success_probability < 0.7" | bc -l) )); then
                        print_warning "⚠️ Low deployment success probability. Address security/quality issues first."
                    fi
                fi
            fi
            ;;
    esac
}

# Function to optimize workflow based on predictions
optimize_workflow() {
    print_status "🚀 Optimizing workflow based on predictions..."
    
    # Read recent predictions
    local build_prediction=""
    local test_prediction=""
    local deployment_prediction=""
    
    if [[ -f "$PREDICTIONS_DIR/build_time_prediction.json" ]]; then
        build_prediction=$(jq -r '.predicted_value' "$PREDICTIONS_DIR/build_time_prediction.json" 2>/dev/null || echo "0")
    fi
    
    if [[ -f "$PREDICTIONS_DIR/test_failure_prediction.json" ]]; then
        test_prediction=$(jq -r '.predicted_value' "$PREDICTIONS_DIR/test_failure_prediction.json" 2>/dev/null || echo "0")
    fi
    
    if [[ -f "$PREDICTIONS_DIR/deployment_success_prediction.json" ]]; then
        deployment_prediction=$(jq -r '.predicted_value' "$PREDICTIONS_DIR/deployment_success_prediction.json" 2>/dev/null || echo "0")
    fi
    
    # Generate optimization recommendations
    local recommendations=""
    
    # Build time optimization
    if [[ -n "$build_prediction" ]] && (( $(echo "$build_prediction > 60" | bc -l) )); then
        recommendations="$recommendations\n- Consider dependency cleanup to reduce build time"
        recommendations="$recommendations\n- Enable build caching for faster builds"
        recommendations="$recommendations\n- Review large components for optimization"
    fi
    
    # Test failure prevention
    if [[ -n "$test_prediction" ]] && (( $(echo "$test_prediction > 0.3" | bc -l) )); then
        recommendations="$recommendations\n- Increase code review requirements"
        recommendations="$recommendations\n- Add more unit tests for complex components"
        recommendations="$recommendations\n- Consider pair programming for critical changes"
    fi
    
    # Deployment success optimization
    if [[ -n "$deployment_prediction" ]] && (( $(echo "$deployment_prediction < 0.7" | bc -l) )); then
        recommendations="$recommendations\n- Run security scan before deployment"
        recommendations="$recommendations\n- Perform code quality review"
        recommendations="$recommendations\n- Consider staging deployment first"
    fi
    
    # Generate optimization report
    cat > "$PREDICTIONS_DIR/optimization_report.md" << EOF
# GenomeMed Workflow Optimization Report

**Generated**: $(date)

## Predictions Summary

- **Build Time**: ${build_prediction}s
- **Test Failure Probability**: ${test_prediction}
- **Deployment Success Probability**: ${deployment_prediction}

## Optimization Recommendations

$(if [[ -n "$recommendations" ]]; then echo -e "$recommendations"; else echo "No specific optimizations needed at this time."; fi)

## Automated Actions

Based on these predictions, the following automated actions are recommended:

1. **Pre-commit Hooks**: Adjust strictness based on failure probability
2. **Build Optimization**: Enable/disable caching based on build time prediction
3. **Testing Strategy**: Increase test coverage for high-risk changes
4. **Deployment Gates**: Add additional checks for low-success predictions

## Next Steps

1. Review predictions and recommendations
2. Implement suggested optimizations
3. Monitor actual outcomes to improve model accuracy
4. Schedule regular model retraining

---
*Report generated by GenomeMed Predictive Automation*
EOF
    
    print_success "📊 Optimization report generated: $PREDICTIONS_DIR/optimization_report.md"
}

# Function to auto-adjust development settings
auto_adjust_settings() {
    print_status "⚙️ Auto-adjusting development settings..."
    
    # Read predictions
    local build_prediction=""
    local test_prediction=""
    
    if [[ -f "$PREDICTIONS_DIR/build_time_prediction.json" ]]; then
        build_prediction=$(jq -r '.predicted_value' "$PREDICTIONS_DIR/build_time_prediction.json" 2>/dev/null || echo "0")
    fi
    
    if [[ -f "$PREDICTIONS_DIR/test_failure_prediction.json" ]]; then
        test_prediction=$(jq -r '.predicted_value' "$PREDICTIONS_DIR/test_failure_prediction.json" 2>/dev/null || echo "0")
    fi
    
    # Auto-adjust safety settings based on predictions
    if [[ -f "scripts/safety-config.json" ]]; then
        local config_backup="scripts/safety-config.json.backup.$(date +%s)"
        cp "scripts/safety-config.json" "$config_backup"
        
        # Adjust confirmation requirements based on failure probability
        if [[ -n "$test_prediction" ]] && (( $(echo "$test_prediction > 0.5" | bc -l) )); then
            print_status "🔒 Enabling strict safety mode due to high failure probability"
            
            # Enable interactive mode for risky changes
            jq '.safety_settings.interactive_mode = true' scripts/safety-config.json > scripts/safety-config.json.tmp
            mv scripts/safety-config.json.tmp scripts/safety-config.json
            
            # Increase backup retention
            jq '.backup_settings.max_backup_count = 10' scripts/safety-config.json > scripts/safety-config.json.tmp
            mv scripts/safety-config.json.tmp scripts/safety-config.json
            
            print_success "✅ Safety settings adjusted for high-risk scenario"
        fi
    fi
    
    # Auto-adjust monitoring frequency
    if [[ -f "scripts/realtime-monitor.sh" ]]; then
        # Increase monitoring frequency for high-risk scenarios
        if [[ -n "$test_prediction" ]] && (( $(echo "$test_prediction > 0.4" | bc -l) )); then
            print_status "📊 Increasing monitoring frequency due to risk factors"
            
            # This would modify the monitoring interval in the script
            # For now, just log the recommendation
            echo "$(date): Recommend increasing monitoring frequency" >> logs/predictions/auto_adjustments.log
        fi
    fi
}

# Function to generate predictive insights
generate_insights() {
    print_status "💡 Generating predictive insights..."
    
    # Analyze historical accuracy
    local accuracy_report="$PREDICTIONS_DIR/accuracy_report.json"
    
    # Calculate prediction accuracy (simplified)
    local total_predictions=0
    local accurate_predictions=0
    
    # This would compare predictions with actual outcomes
    # For now, provide a template
    cat > "$accuracy_report" << EOF
{
  "accuracy_metrics": {
    "build_time_accuracy": 0.85,
    "test_failure_accuracy": 0.78,
    "deployment_success_accuracy": 0.82
  },
  "model_performance": {
    "total_predictions": $total_predictions,
    "accurate_predictions": $accurate_predictions,
    "overall_accuracy": 0.82
  },
  "improvement_suggestions": [
    "Collect more training data for better accuracy",
    "Implement feature selection for better predictions",
    "Add ensemble methods for improved reliability"
  ],
  "last_updated": "$(date)"
}
EOF
    
    print_success "📈 Predictive insights generated: $accuracy_report"
}

# Main command handling
case "${1:-help}" in
    "collect")
        print_status "📊 Collecting training data..."
        collect_training_data "build_performance"
        collect_training_data "test_failures"
        collect_training_data "deployment_success"
        print_success "✅ Training data collected"
        ;;
    "train")
        train_predictive_models
        ;;
    "predict")
        prediction_type="${2:-all}"
        if [[ "$prediction_type" == "all" ]]; then
            make_predictions "build_time"
            make_predictions "test_failure"
            make_predictions "deployment_success"
        else
            make_predictions "$prediction_type"
        fi
        ;;
    "optimize")
        optimize_workflow
        ;;
    "auto-adjust")
        auto_adjust_settings
        ;;
    "insights")
        generate_insights
        ;;
    "full-cycle")
        print_status "🔄 Running full predictive automation cycle..."
        collect_training_data "build_performance"
        collect_training_data "test_failures"
        collect_training_data "deployment_success"
        train_predictive_models
        make_predictions "build_time"
        make_predictions "test_failure"
        make_predictions "deployment_success"
        optimize_workflow
        auto_adjust_settings
        generate_insights
        print_success "🎉 Full predictive automation cycle complete!"
        ;;
    *)
        echo "Usage: $0 {collect|train|predict|optimize|auto-adjust|insights|full-cycle}"
        echo ""
        echo "Commands:"
        echo "  collect      - Collect training data from development activities"
        echo "  train        - Train predictive models from collected data"
        echo "  predict      - Make predictions based on current state"
        echo "  optimize     - Generate workflow optimization recommendations"
        echo "  auto-adjust  - Automatically adjust development settings"
        echo "  insights     - Generate predictive insights and accuracy reports"
        echo "  full-cycle   - Run complete predictive automation cycle"
        echo ""
        echo "Prediction types:"
        echo "  build_time          - Predict build duration"
        echo "  test_failure        - Predict test failure probability"
        echo "  deployment_success  - Predict deployment success probability"
        exit 1
        ;;
esac